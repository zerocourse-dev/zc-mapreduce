# frozen_string_literal: true

# MapReduce Word Counter
#
# A mini MapReduce framework in Ruby. Split text into chunks, map each chunk
# to (word, 1) pairs using worker threads, shuffle/group by key, then reduce
# to get final word counts. Compare single-threaded vs multi-threaded.
#
# Hint: Implement in this order:
#   1. split_into_chunks (text splitting)
#   2. map_chunk (word extraction + normalization)
#   3. shuffle (group pairs by key)
#   4. reduce (sum counts per key)
#   5. word_count (single-threaded pipeline)
#   6. word_count_parallel (multi-threaded pipeline)
#   7. top_n, generate_report (analysis)

class MapReduce
  # Split text into approximately `chunk_count` equal-sized chunks.
  # Split on whitespace boundaries (never break a word in half).
  #
  # @param text [String] input text
  # @param chunk_count [Integer] number of chunks (positive)
  # @return [Array<String>] array of text chunks
  # @raise [ArgumentError] if chunk_count is not positive
  #
  # Examples:
  #   split_into_chunks("hello world foo bar", 2) => ["hello world", "foo bar"]
  def split_into_chunks(text, chunk_count)
    raise NotImplementedError, "Implement split_into_chunks"
  end

  # Map a chunk of text to an array of [word, 1] pairs.
  # Normalize: downcase, strip punctuation (keep only letters, digits, hyphens).
  # Skip empty strings after normalization.
  #
  # @param chunk [String] a text chunk
  # @return [Array<Array>] array of [word, 1] pairs
  #
  # Examples:
  #   map_chunk("Hello, World!") => [["hello", 1], ["world", 1]]
  #   map_chunk("it's a test")   => [["it's", 1], ["a", 1], ["test", 1]]
  def map_chunk(chunk)
    raise NotImplementedError, "Implement map_chunk"
  end

  # Shuffle/group pairs by key.
  # Takes an array of [word, count] pairs and groups them into a hash.
  #
  # @param pairs [Array<Array>] array of [word, count] pairs
  # @return [Hash<String, Array<Integer>>] word => [1, 1, 1, ...]
  #
  # Examples:
  #   shuffle([["hello", 1], ["world", 1], ["hello", 1]])
  #   => { "hello" => [1, 1], "world" => [1] }
  def shuffle(pairs)
    raise NotImplementedError, "Implement shuffle"
  end

  # Reduce grouped pairs by summing counts for each key.
  #
  # @param grouped [Hash<String, Array<Integer>>] word => [counts]
  # @return [Hash<String, Integer>] word => total_count
  #
  # Examples:
  #   reduce({ "hello" => [1, 1, 1], "world" => [1] })
  #   => { "hello" => 3, "world" => 1 }
  def reduce(grouped)
    raise NotImplementedError, "Implement reduce"
  end

  # Run the full MapReduce pipeline single-threaded.
  #
  # @param text [String] input text
  # @param chunk_count [Integer] number of chunks
  # @return [Hash<String, Integer>] word => count
  def word_count(text, chunk_count: 4)
    raise NotImplementedError, "Implement word_count"
  end

  # Run the full MapReduce pipeline with parallel map phase using threads.
  # Each chunk is processed by a separate thread.
  #
  # @param text [String] input text
  # @param chunk_count [Integer] number of chunks (also number of threads)
  # @return [Hash<String, Integer>] word => count
  def word_count_parallel(text, chunk_count: 4)
    raise NotImplementedError, "Implement word_count_parallel"
  end

  # Return the top N words by count, sorted by count descending then alphabetically.
  #
  # @param counts [Hash<String, Integer>] word => count
  # @param n [Integer] number of top words
  # @return [Array<Array>] array of [word, count] pairs
  #
  # Examples:
  #   top_n({ "the" => 10, "a" => 5, "is" => 5 }, 2) => [["the", 10], ["a", 5]]
  def top_n(counts, n)
    raise NotImplementedError, "Implement top_n"
  end

  # Count unique words in the result.
  #
  # @param counts [Hash<String, Integer>]
  # @return [Integer]
  def unique_word_count(counts)
    raise NotImplementedError, "Implement unique_word_count"
  end

  # Count total words (sum of all counts).
  #
  # @param counts [Hash<String, Integer>]
  # @return [Integer]
  def total_word_count(counts)
    raise NotImplementedError, "Implement total_word_count"
  end

  # Generate a markdown report of word count results.
  #
  # @param counts [Hash<String, Integer>] word => count
  # @param top [Integer] number of top words to show
  # @return [String] markdown-formatted report
  def generate_report(counts, top: 10)
    raise NotImplementedError, "Implement generate_report"
  end
end
