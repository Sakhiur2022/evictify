#!/usr/bin/env python3
"""Run OpenEvolve (from third_party, unmodified) on the buffer-cache policy.

    python3 evolve/run_openevolve.py [ITERATIONS] [--output DIR] [--config FILE] [--fitness pareto|win_all|raw]
                                     [--seed FILE] [--no-check] [--no-api] [--dry-run] [--checkpoint DIR] [...passed to OpenEvolve]

What it does for you:
  * finds third_party/openevolve and imports it in place (no pip install -e, no files written there)
  * preflight (oe_check.py): dependencies, config vs THIS OpenEvolve's Config class, API key, Gemini model names
  * writes <output>/config.resolved.yaml (absolute seed paths, unknown keys dropped, model names verified; no secrets inside)
  * runs OpenEvolve's own CLI with evolve/evaluator_pareto.py as the evaluator (real-tick pareto fitness by default)
Needs OPENAI_API_KEY (holding your Gemini key; GEMINI_API_KEY is accepted as a fallback).
"""
import argparse, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import oe_env


def seed_check(main_seed, island_seeds):
    """Evaluate the seeds exactly like OpenEvolve will (same evaluator, in this process) BEFORE starting. An infrastructure bug (build
    problem, unwritable cache, missing tool) then fails here with a traceback, instead of as a confusing OpenEvolve error."""
    import time
    import evaluator_pareto                      # sets XV6_EVO_FITNESS default; exposes evaluate()
    print("\n6) seed evaluation (the same code path OpenEvolve will use)")
    seeds = [(main_seed, True)] + [(p, False) for p in island_seeds if p and os.path.abspath(p) != os.path.abspath(main_seed)]
    for path, is_main in seeds:
        t0 = time.time()
        r = evaluator_pareto.evaluate(path)
        m, a = r.metrics, r.artifacts
        name = os.path.basename(path)
        if m.get("valid", 0) != 1.0:
            msg = f"seed {name} did not evaluate: {a.get('error', '?')}\n{a.get('details', '')[-1500:]}"
            if is_main:
                sys.exit("  [FAIL] " + msg)
            print("  [warn] " + msg)
            continue
        print(f"  [ok]   {name}: combined_score {m['combined_score']:.4f}  ({time.time() - t0:.0f}s)")
        if is_main and abs(m["combined_score"] - 1.0) > 0.03 and os.environ.get("XV6_EVO_FITNESS") != "raw":
            print(f"  [warn] the main seed should score ~1.000 against itself under this fitness, got {m['combined_score']:.4f}: "
                  "check that --seed is the expert (seeds/dual_expert.h)")


def main():
    # NOTE: everything lives in main() behind the __main__ guard on purpose: OpenEvolve's worker pool uses the "spawn"
    # start method, which re-imports this file in every worker; top-level code here would run the launcher again.
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("iterations", nargs="?", type=int, default=400)
    ap.add_argument("--config", default=os.path.join(HERE, "config_gemini.yaml"))
    ap.add_argument("--output", default=os.path.join(HERE, "openevolve_gemini"))
    ap.add_argument("--seed", default=os.path.join(HERE, "seeds", "dual_expert.h"), help="initial program (island 0)")
    ap.add_argument("--fitness", default=os.environ.get("XV6_EVO_FITNESS", "pareto"), choices=["pareto", "win_all", "raw"])
    ap.add_argument("--no-check", action="store_true", help="skip the preflight")
    ap.add_argument("--no-api", action="store_true", help="preflight without contacting the API")
    ap.add_argument("--no-chat", action="store_true", help="preflight: do not send the 1-token chat request per model")
    ap.add_argument("--no-seed-check", action="store_true", help="do not evaluate the island seeds before starting OpenEvolve")
    ap.add_argument("--dry-run", action="store_true", help="do everything except starting the evolution")
    args, passthrough = ap.parse_known_args()

    os.environ["XV6_EVO_FITNESS"] = args.fitness
    os.environ["PYTHONDONTWRITEBYTECODE"] = "1"
    if not os.environ.get("OPENAI_API_KEY") and os.environ.get("GEMINI_API_KEY"):
        os.environ["OPENAI_API_KEY"] = os.environ["GEMINI_API_KEY"]

    import oe_check
    auto = os.environ.get("XV6_EVO_AUTO_MODELS", "1") != "0"
    if args.no_check:
        import yaml
        oe, d = oe_env.import_openevolve()
        from openevolve.config import Config
        cfg, dropped = oe_env.prune_unknown(yaml.safe_load(open(args.config)), Config)
        for k in dropped:
            print(f"WARNING: this OpenEvolve has no config key '{k}': dropped")
    else:
        good, cfg = oe_check.run_checks(args.config, api=not args.no_api, chat=not args.no_chat, auto=auto)
        if not good:
            sys.exit("preflight failed: fix the [FAIL] lines above (or --no-check to skip)")

    out = os.path.abspath(args.output)
    os.makedirs(out, exist_ok=True)
    cfg_dir = os.path.dirname(os.path.abspath(args.config))
    isl = cfg.get("database", {}).get("island_initial_programs")
    if isl:
        cfg["database"]["island_initial_programs"] = [None if p is None else (p if os.path.isabs(p) else os.path.join(cfg_dir, p)) for p in isl]
    import yaml
    resolved = os.path.join(out, "config.resolved.yaml")
    yaml.safe_dump(cfg, open(resolved, "w"), sort_keys=False)

    argv = [os.path.join(oe_env.find_openevolve() or "", "openevolve-run.py"), os.path.abspath(args.seed),
            os.path.join(HERE, "evaluator_pareto.py"), "--config", resolved, "--iterations", str(args.iterations),
            "--output", out, *passthrough]
    if not args.no_check and not args.no_seed_check and not args.dry_run:
        seed_check(args.seed, cfg.get("database", {}).get("island_initial_programs") or [])

    print("\nfitness :", args.fitness, "\nconfig  :", resolved, "\ncommand :", "python3", *argv, flush=True)
    if args.dry_run:
        sys.exit(0)
    sys.argv = argv
    from openevolve import cli
    sys.exit(cli.main())


if __name__ == "__main__":
    main()
