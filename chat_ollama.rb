#!/usr/bin/env ruby
# frozen_string_literal: true

# Article, section 4 — Local models: Ollama.
# Chat via Ollama (models run locally). Requires Ollama running: ollama serve, ollama pull llama3.2

require "dotenv/load"
require "faraday"
require "langchain"

url = ENV["OLLAMA_URL"] || "http://localhost:11434"
model = ENV["OLLAMA_MODEL"] || "llama3.2"
llm = Langchain::LLM::Ollama.new(url: url, default_options: { completion_model: model })

puts "Sending request to Ollama (#{url}, model: #{model})..."
response = llm.complete(prompt: "Explain in two short sentences what RAG is.")

puts "\nResponse:"
puts response.completion
if response.respond_to?(:prompt_tokens) && response.respond_to?(:completion_tokens)
  puts "\n(tokens: prompt=#{response.prompt_tokens}, completion=#{response.completion_tokens})"
end
