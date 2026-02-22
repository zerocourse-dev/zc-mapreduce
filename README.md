# MapReduce Word Counter

A ZeroCourse project for Course 4.3: Parallel and Concurrent Algorithms (Weeks 8-10).

## What You'll Build

Implement a mini MapReduce framework in Ruby. Split text into chunks, process each chunk with worker threads that emit `(word, 1)` pairs, group by key, then reduce to get final word counts.

| Method | Description |
|--------|-------------|
| `split_into_chunks(text, chunk_count)` | Split text on word boundaries |
| `map_chunk(chunk)` | Extract `[word, 1]` pairs (downcase, strip punctuation) |
| `shuffle(pairs)` | Group pairs by key into `{ word => [1, 1, ...] }` |
| `reduce(grouped)` | Sum counts per key into `{ word => count }` |
| `word_count(text, chunk_count:)` | Single-threaded MapReduce pipeline |
| `word_count_parallel(text, chunk_count:)` | Multi-threaded map phase |
| `top_n(counts, n)` | Top N words by frequency |
| `unique_word_count(counts)` | Number of unique words |
| `total_word_count(counts)` | Sum of all word counts |
| `generate_report(counts, top:)` | Markdown summary report |

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/map_reduce.rb` and implement each method.

4. Run the tests again to check your progress.

## Tips

- Start with `map_chunk` and `shuffle` — they're pure functions, easy to test.
- `reduce` is trivial once `shuffle` works.
- `word_count` strings together: split → map each chunk → flatten → shuffle → reduce.
- `word_count_parallel` is the same pipeline but spawns a `Thread` per chunk for the map phase.
- Use `Thread.new` and `.join` (or `.value`) for parallelism — no external gems needed.

## Running Tests

```bash
bundle exec rspec                        # Run all tests
bundle exec rspec --format doc           # Verbose output
bundle exec rspec spec/ -e "shuffle"     # Run only specific tests
```
