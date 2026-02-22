# frozen_string_literal: true

require "spec_helper"

RSpec.describe MapReduce do
  subject(:mr) { described_class.new }

  let(:sample_text) do
    "the quick brown fox jumps over the lazy dog the fox the dog"
  end

  # ── split_into_chunks ──

  describe "#split_into_chunks" do
    it "splits text into the requested number of chunks" do
      chunks = mr.split_into_chunks(sample_text, 3)
      expect(chunks.length).to eq(3)
    end

    it "preserves all words across chunks" do
      chunks = mr.split_into_chunks(sample_text, 3)
      all_words = chunks.flat_map(&:split)
      expect(all_words).to eq(sample_text.split)
    end

    it "never breaks a word in half" do
      chunks = mr.split_into_chunks(sample_text, 4)
      chunks.each do |chunk|
        chunk.split.each do |word|
          expect(sample_text.split).to include(word)
        end
      end
    end

    it "returns single chunk for chunk_count of 1" do
      chunks = mr.split_into_chunks(sample_text, 1)
      expect(chunks.length).to eq(1)
      expect(chunks[0].split).to eq(sample_text.split)
    end

    it "raises ArgumentError for non-positive chunk_count" do
      expect { mr.split_into_chunks("hello", 0) }.to raise_error(ArgumentError)
    end

    it "handles empty text" do
      chunks = mr.split_into_chunks("", 3)
      non_empty = chunks.reject(&:empty?)
      expect(non_empty).to be_empty
    end
  end

  # ── map_chunk ──

  describe "#map_chunk" do
    it "returns [word, 1] pairs" do
      pairs = mr.map_chunk("hello world")
      expect(pairs).to eq([["hello", 1], ["world", 1]])
    end

    it "downcases words" do
      pairs = mr.map_chunk("Hello WORLD")
      expect(pairs).to eq([["hello", 1], ["world", 1]])
    end

    it "strips punctuation" do
      pairs = mr.map_chunk("Hello, World!")
      expect(pairs).to eq([["hello", 1], ["world", 1]])
    end

    it "handles empty chunk" do
      expect(mr.map_chunk("")).to eq([])
    end

    it "preserves hyphens within words" do
      pairs = mr.map_chunk("well-known fact")
      words = pairs.map(&:first)
      expect(words).to include("well-known")
    end
  end

  # ── shuffle ──

  describe "#shuffle" do
    it "groups pairs by key" do
      pairs = [["hello", 1], ["world", 1], ["hello", 1]]
      grouped = mr.shuffle(pairs)
      expect(grouped["hello"]).to eq([1, 1])
      expect(grouped["world"]).to eq([1])
    end

    it "handles empty input" do
      expect(mr.shuffle([])).to eq({})
    end

    it "handles single pair" do
      grouped = mr.shuffle([["hello", 1]])
      expect(grouped).to eq({ "hello" => [1] })
    end
  end

  # ── reduce ──

  describe "#reduce" do
    it "sums counts for each key" do
      grouped = { "hello" => [1, 1, 1], "world" => [1] }
      expect(mr.reduce(grouped)).to eq({ "hello" => 3, "world" => 1 })
    end

    it "handles empty input" do
      expect(mr.reduce({})).to eq({})
    end

    it "handles single-count words" do
      grouped = { "a" => [1], "b" => [1], "c" => [1] }
      expect(mr.reduce(grouped)).to eq({ "a" => 1, "b" => 1, "c" => 1 })
    end
  end

  # ── word_count (single-threaded) ──

  describe "#word_count" do
    it "counts words correctly" do
      counts = mr.word_count(sample_text)
      expect(counts["the"]).to eq(4)
      expect(counts["fox"]).to eq(2)
      expect(counts["dog"]).to eq(2)
      expect(counts["quick"]).to eq(1)
    end

    it "handles empty text" do
      expect(mr.word_count("")).to eq({})
    end

    it "normalizes case and punctuation" do
      counts = mr.word_count("Hello, hello, HELLO!")
      expect(counts["hello"]).to eq(3)
    end

    it "uses specified chunk count" do
      counts = mr.word_count(sample_text, chunk_count: 2)
      expect(counts["the"]).to eq(4)
    end
  end

  # ── word_count_parallel ──

  describe "#word_count_parallel" do
    it "produces same results as single-threaded" do
      sequential = mr.word_count(sample_text)
      parallel = mr.word_count_parallel(sample_text)
      expect(parallel).to eq(sequential)
    end

    it "handles empty text" do
      expect(mr.word_count_parallel("")).to eq({})
    end

    it "works with more chunks than words" do
      counts = mr.word_count_parallel("hello world", chunk_count: 10)
      expect(counts["hello"]).to eq(1)
      expect(counts["world"]).to eq(1)
    end

    it "counts large text correctly" do
      large_text = (["alpha beta gamma"] * 100).join(" ")
      counts = mr.word_count_parallel(large_text, chunk_count: 8)
      expect(counts["alpha"]).to eq(100)
      expect(counts["beta"]).to eq(100)
      expect(counts["gamma"]).to eq(100)
    end
  end

  # ── top_n ──

  describe "#top_n" do
    let(:counts) { { "the" => 10, "a" => 5, "is" => 5, "fox" => 3, "dog" => 1 } }

    it "returns top N words by count descending" do
      result = mr.top_n(counts, 2)
      expect(result.length).to eq(2)
      expect(result[0]).to eq(["the", 10])
    end

    it "breaks ties alphabetically" do
      result = mr.top_n(counts, 3)
      # "a" and "is" both have 5, "a" comes first alphabetically
      expect(result[1]).to eq(["a", 5])
      expect(result[2]).to eq(["is", 5])
    end

    it "returns all words if n exceeds count" do
      result = mr.top_n(counts, 100)
      expect(result.length).to eq(5)
    end

    it "handles empty counts" do
      expect(mr.top_n({}, 5)).to eq([])
    end
  end

  # ── unique_word_count ──

  describe "#unique_word_count" do
    it "returns the number of unique words" do
      counts = { "hello" => 3, "world" => 1, "foo" => 2 }
      expect(mr.unique_word_count(counts)).to eq(3)
    end

    it "returns 0 for empty counts" do
      expect(mr.unique_word_count({})).to eq(0)
    end
  end

  # ── total_word_count ──

  describe "#total_word_count" do
    it "returns the sum of all counts" do
      counts = { "hello" => 3, "world" => 1, "foo" => 2 }
      expect(mr.total_word_count(counts)).to eq(6)
    end

    it "returns 0 for empty counts" do
      expect(mr.total_word_count({})).to eq(0)
    end
  end

  # ── generate_report ──

  describe "#generate_report" do
    it "produces a markdown string" do
      counts = mr.word_count(sample_text)
      report = mr.generate_report(counts, top: 3)
      expect(report).to include("the")
      expect(report).to include("4")
    end

    it "includes total and unique word counts" do
      counts = mr.word_count(sample_text)
      report = mr.generate_report(counts)
      expect(report).to match(/[Tt]otal/)
      expect(report).to match(/[Uu]nique/)
    end
  end
end
