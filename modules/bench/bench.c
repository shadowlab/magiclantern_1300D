/* Benchmarks */

#include <module.h>
#include <dryos.h>
#include <bmp.h>
#include <menu.h>
#include <screenshot.h>
#include <console.h>
#include <version.h>
#include <property.h>
#include <zebra.h>
#include <edmac-memcpy.h>
#include <powersave.h>
#include <shoot.h>
#include <config.h>
#include <notify_box.h>

#include "cache.c"

extern void peaking_benchmark();
extern void menu_benchmark();

/* fixme: how to use multiple files without exporting a bunch of symbols from the module? */
#include "card_bench.c"
#include "mem_bench.c"
#include "mem_perf.c"

static struct menu_entry bench_menu[] =
{
    {
        .name        = "Benchmarks",
        .select        = menu_open_submenu,
        .help = "Check how fast is your camera. Card, CPU, graphics...",
        .submenu_width = 650,
        .children =  (struct menu_entry[]) {
            {
                .name        = "Card Benchmarks",
                .select        = menu_open_submenu,
                .help = "CF or SD card benchmarks",
                .children =  (struct menu_entry[]) {
                    {
                        .name = "Quick R/W benchmark (1 min)",
                        .select = run_in_separate_task,
                        .priv = card_benchmark_task_quick,
                        .help = "Check card read/write speed with a 16MB buffer. Uses a 1GB temp file.",
                        .help2 = "For raw video, you want to run it either in movie mode or in PLAY mode."
                    },
                    {
                        .name = "CF+SD write benchmark (1 min)",
                        .select = run_in_separate_task,
                        .priv = twocard_benchmark_task,
                        .help = "Write speed on both CF and SD cards at the same time.",
                        .shidden = 1,   /* only appears if you have two cards inserted */
                    },
                    {
                        .name = "Buffer R/W benchmark (5 min)",
                        .select = run_in_separate_task,
                        .priv = card_benchmark_task_full,
                        .help = "Checks various buffer sizes. You don't need it for raw video benchmarks,",
                        .help2 = "but if you want to optimize the video buffering algorithms, try it."
                    },
                    {
                        .name = "Buffer write benchmark (inf)",
                        .select = run_in_separate_task,
                        .priv = card_bufsize_benchmark_task,
                        .help = "Experiment for finding optimal write buffer sizes.",
                        .help2 = "Results saved in BENCH.LOG."
                    },
                    MENU_EOL,
                },
            },
            {
                .name        = "Memory Benchmarks",
                .select        = menu_open_submenu,
                .help = "Memory or cache benchmarks",
                .children =  (struct menu_entry[]) {
                    {
                        .name = "Memcpy benchmark (20s)",
                        .select = run_in_separate_task,
                        .priv = mem_benchmark_simple_task,
                        .help = "Check memcpy speed using different subsystems.",
                        .help2 = "(memcpy, dma_memcpy, DMA unit, EDMAC unit)"
                    },
                    {
                        .name = "Memory benchmark (1 min)",
                        .select = run_in_separate_task,
                        .priv = mem_benchmark_task,
                        .help = "Check memory read/write speed using different methods.",
                        .help2 = "(cacheable, uncacheable, EDMAC, different data types...)"
                    },
                    {
                        .name = "Cache benchmark (RAM)",
                        .select = run_in_separate_task,
                        .priv = mem_perf_test_cached,
                        .help = "Detect RAM cache size by benchmarking (look for a sharp speed drop).",
                        .help2 = "Tip: load the 'plot' module to get a nice graph.",
                    },
                    {
                        .name = "Cache benchmark (RAM, no cache)",
                        .select = run_in_separate_task,
                        .priv = mem_perf_test_uncached,
                        .help = "This checks if the speed drop is indeed caused by cache overflow.",
                        .help2 = "Tip: load the 'plot' module to get a nice graph.",
                    },
                    {
                        .name = "Cache benchmark (ROM)",
                        .select = run_in_separate_task,
                        .priv = mem_perf_test_rom,
                        .help = "Detect ROM cache size by benchmarking (look for a sharp speed drop).",
                        .help2 = "Tip: load the 'plot' module to get a nice graph.",
                    },
                    MENU_EOL,
                },
            },
            {
                .name        = "Misc Benchmarks",
                .select        = menu_open_submenu,
                .help = "Benchmarks for focus peaking and menu backend (for now)",
                .children =  (struct menu_entry[]) {
                    {
                        .name = "Focus peaking benchmark (30s)",
                        .select = run_in_separate_task,
                        .priv = peaking_benchmark,
                        .help = "Check how fast peaking runs in PLAY mode (1000 iterations).",
                        .help2 = "You should have a valid image on the card."
                    },
                    {
                        .name = "Menu benchmark (10s)",
                        .select = run_in_separate_task,
                        .priv = menu_benchmark,
                        .help = "Check speed of menu backend."
                    },
                    MENU_EOL,
                },
            },
            MENU_EOL,
        }
    },
};

/* fixme: only iterates the card benchmarks submenu */
static struct menu_entry * bench_menu_entry(const char* entry_name)
{
    /* menu entries are not yet linked, so iterate as in array, not as in linked list */
    for(struct menu_entry * entry = bench_menu[0].children[0].children ; !MENU_IS_EOL(entry) ; entry++ )
    {
        if (entry != NULL && entry->name != NULL && entry_name != NULL)
        {
            if (streq(entry->name, entry_name))
            {
                return entry;
            }
        }
    }
    return 0;
}

/* fixme: move to core */
static void bench_menu_show(const char* entry_name)
{
    struct menu_entry * entry = bench_menu_entry(entry_name);
    if (entry)
    {
        entry->shidden = 0;
    }
    else
    {
        console_show();
        printf("Could not find '%s'\n", entry_name);
    }
}


static void twocard_init()
{
    twocard_mq = (void*)msg_queue_create("twocard", 100);
    bench_menu_show("CF+SD write benchmark (1 min)");
}

/* First-run question: the first time the ML menu is opened, ask whether to
 * benchmark the card. YES runs the quick card benchmark, whose write speed
 * mlv_lite uses to limit the RAW video settings to what the card can write.
 * Either answer is saved (card.bench.asked in magic.cfg), so it is asked once. */

extern int card_bench_asked;    /* src/fio-ml.c */

static volatile int ask_active = 0;     /* question on screen, keys go to us */
static volatile int ask_yes = 1;        /* highlighted answer */
static volatile int ask_answer = -1;    /* -1 = none yet, 0 = NO, 1 = YES */
static volatile int ask_dirty = 1;      /* redraw needed */

static void ask_draw_button(int x, int y, const char * label, int selected)
{
    int fnt = selected
        ? FONT(FONT_LARGE, COLOR_BLACK, COLOR_WHITE)
        : FONT(FONT_LARGE, COLOR_WHITE, COLOR_BLACK);
    bmp_printf(fnt, x, y, " %s ", label);
}

static void ask_draw()
{
    bmp_fill(COLOR_BLACK, 0, 0, 720, 480);
    bmp_printf(FONT(FONT_LARGE, COLOR_WHITE, COLOR_BLACK) | FONT_ALIGN_CENTER, 360, 100,
        "Benchmark your SD card to");
    bmp_printf(FONT(FONT_LARGE, COLOR_WHITE, COLOR_BLACK) | FONT_ALIGN_CENTER, 360, 140,
        "determine max video quality?");
    bmp_printf(FONT(FONT_MED, COLOR_GRAY(60), COLOR_BLACK) | FONT_ALIGN_CENTER, 360, 210,
        "Takes about a minute. RAW video settings");
    bmp_printf(FONT(FONT_MED, COLOR_GRAY(60), COLOR_BLACK) | FONT_ALIGN_CENTER, 360, 240,
        "the card can't keep up with are greyed out.");
    ask_draw_button(220, 300, "YES", ask_yes);
    ask_draw_button(420, 300, "NO", !ask_yes);
    bmp_printf(FONT(FONT_MED, COLOR_GRAY(60), COLOR_BLACK) | FONT_ALIGN_CENTER, 360, 400,
        "LEFT/RIGHT to choose, SET to confirm");
}

static unsigned int bench_keypress_cbr(unsigned int key)
{
    if (!ask_active)
    {
        return 1;
    }

    switch (key)
    {
        case MODULE_KEY_PRESS_LEFT:
        case MODULE_KEY_WHEEL_LEFT:
        case MODULE_KEY_WHEEL_UP:
            ask_yes = 1;
            ask_dirty = 1;
            break;
        case MODULE_KEY_PRESS_RIGHT:
        case MODULE_KEY_WHEEL_RIGHT:
        case MODULE_KEY_WHEEL_DOWN:
            ask_yes = 0;
            ask_dirty = 1;
            break;
        case MODULE_KEY_PRESS_SET:
        case MODULE_KEY_JOY_CENTER:
            ask_answer = ask_yes;
            break;
    }

    /* while the question is on screen, no other key does anything */
    return 0;
}

static void bench_ask_task()
{
    /* wait for the ML menu to be opened for the first time */
    while (!gui_menu_shown())
    {
        msleep(200);
    }
    msleep(500);

    /* show the question in place of the menu */
    gui_stop_menu();
    while (gui_menu_shown())
    {
        msleep(50);
    }
    msleep(300);

    canon_gui_disable_front_buffer();
    ask_yes = 1;
    ask_answer = -1;
    ask_dirty = 1;
    ask_active = 1;

    int last_draw = 0;
    while (ask_answer < 0)
    {
        if (gui_menu_shown())
        {
            /* the menu key bypasses us; keep the question up */
            gui_stop_menu();
            ask_dirty = 1;
        }

        /* redraw on change, and now and then in case something drew over it */
        if (ask_dirty || get_ms_clock() - last_draw > 1000)
        {
            ask_dirty = 0;
            ask_draw();
            last_draw = get_ms_clock();
        }
        msleep(50);
    }

    ask_active = 0;
    card_bench_asked = 1;

    if (ask_answer)
    {
        powersave_prohibit();
        card_benchmark_run(0);
        powersave_permit();
        int card = card_bench_write_speed;
        if (card > 0)
        {
            NotifyBox(5000, "Card writes %d.%d MB/s.\nRAW settings over that are greyed out.",
                card / 100, (card / 10) % 10);
        }
    }
    else
    {
        clrscr();
        canon_gui_enable_front_buffer(1);
    }

    /* save now, so the question isn't asked again even without a clean shutdown */
    config_save();
}

static unsigned int bench_init()
{
    int cf_present = is_dir("A:/");
    int sd_present = is_dir("B:/");
    
    if (cf_present && sd_present)
    {
        twocard_init();
    }
    
    menu_add("Debug", bench_menu, COUNT(bench_menu));
    
    if (!card_bench_asked)
    {
        /* same stack size as the menu's benchmark task: the benchmark
         * overflowed a 4 KB stack, and its result was lost */
        task_create("bench_ask", 0x1a, 0x8000, bench_ask_task, (void*)0);
    }

    return 0;
}

static unsigned int bench_deinit()
{
    return 0;
}

MODULE_INFO_START()
    MODULE_INIT(bench_init)
    MODULE_DEINIT(bench_deinit)
MODULE_INFO_END()

MODULE_CBRS_START()
    MODULE_CBR(CBR_KEYPRESS, bench_keypress_cbr, 0)
MODULE_CBRS_END()
