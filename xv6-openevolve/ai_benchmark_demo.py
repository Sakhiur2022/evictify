import csv
import json
import os
from pathlib import Path
from datetime import datetime

from openai import OpenAI

BASE_DIR = Path(__file__).resolve().parent
CSV_FILE = BASE_DIR.parent / "results.csv"
ENV_FILE = BASE_DIR / ".env"
LOG_DIR = BASE_DIR / "ai_api_logs"

MODEL = "openai/gpt-oss-20b"


def load_api_key():
    key = os.environ.get("GROQ_API_KEY")

    if key:
        return key

    if ENV_FILE.exists():
        for line in ENV_FILE.read_text().splitlines():
            name, separator, value = line.partition("=")
            if separator and name.strip() == "GROQ_API_KEY":
                return value.strip().strip('"').strip("'")

    raise RuntimeError("GROQ_API_KEY was not found in .env")


def collect_metrics():
    if not CSV_FILE.exists():
        raise FileNotFoundError(f"Benchmark CSV not found: {CSV_FILE}")

    groups = {}

    with CSV_FILE.open(newline="") as file:
        reader = csv.DictReader(file)

        for row in reader:
            key = (row["policy"], row["lookup"])

            if key not in groups:
                groups[key] = {
                    "policy": row["policy"],
                    "lookup": row["lookup"],
                    "runs": 0,
                    "requests": 0,
                    "hits": 0,
                    "misses": 0,
                    "total_us": 0,
                }

            group = groups[key]
            group["runs"] += 1
            group["requests"] += int(row["requests"])
            group["hits"] += int(row["hits"])
            group["misses"] += int(row["misses"])
            group["total_us"] += int(row["total_us"])

    results = []

    for group in groups.values():
        requests = group["requests"]

        group["hit_rate_percent"] = round(
            group["hits"] / requests * 100, 2
        ) if requests else 0

        group["miss_rate_percent"] = round(
            group["misses"] / requests * 100, 2
        ) if requests else 0

        group["average_total_us"] = round(
            group["total_us"] / group["runs"], 2
        ) if group["runs"] else 0

        results.append(group)

    return results


def main():
    print("Reading benchmark results...")

    metrics = collect_metrics()

    print("\nBenchmark metrics:")
    print("-" * 65)

    for item in metrics:
        print(
            f'{item["policy"]:10} | {item["lookup"]:5} | '
            f'Requests: {item["requests"]:8} | '
            f'Hits: {item["hits"]:8} | '
            f'Misses: {item["misses"]:8} | '
            f'Hit rate: {item["hit_rate_percent"]:6.2f}%'
        )

    prompt = f"""
You are an operating systems performance analysis assistant.

Analyze these actual xv6 buffer-cache benchmark results.

The benchmark compares LRU, CLOCK, and CLOCK-NR replacement policies.
The lookup methods are list and hash.

Metrics are aggregated across benchmark runs. Hit rate and miss rate
are calculated using total hits, misses, and requests.

Benchmark data:
{json.dumps(metrics, indent=2)}

Please provide:
1. A brief explanation of the results.
2. A comparison of the replacement policies.
3. Which policy has the highest hit rate for each lookup method.
4. Which policy has the lowest average modeled total cost for each lookup method.
5. A short conclusion.

Important:
- Use only the supplied measurements.
- Do not invent numbers.
- Explain that modeled cost is not wall-clock execution time.
- Do not claim that the AI changed or optimized the replacement policy.
"""

    print("\nConnecting to Groq AI...")

    client = OpenAI(
        api_key=load_api_key(),
        base_url="https://api.groq.com/openai/v1",
    )

    response = client.chat.completions.create(
        model=MODEL,
        messages=[
            {
                "role": "system",
                "content": "You analyze operating systems benchmark results accurately."
            },
            {
                "role": "user",
                "content": prompt
            }
        ],
        max_tokens=1000,
        temperature=0.3,
    )

    ai_answer = response.choices[0].message.content or "(No response text returned.)"

    print("\n" + "=" * 65)
    print("AI BENCHMARK ANALYSIS")
    print("=" * 65)
    print(ai_answer)
    print("=" * 65)

    LOG_DIR.mkdir(exist_ok=True)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    log_file = LOG_DIR / f"ai_analysis_{timestamp}.json"

    log_data = {
        "timestamp": datetime.now().isoformat(),
        "provider": "Groq",
        "model": MODEL,
        "benchmark_file": str(CSV_FILE),
        "metrics": metrics,
        "prompt": prompt,
        "ai_response": ai_answer,
    }

    log_file.write_text(json.dumps(log_data, indent=2))

    print(f"\nAI prompt and response saved to:\n{log_file}")


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"\nERROR: {type(error).__name__}: {error}")
        raise SystemExit(1)
