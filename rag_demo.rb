#!/usr/bin/env ruby
# frozen_string_literal: true

# Article, section 5 — RAG in Ruby.
# Example: vector store (pgvector) + question over context.
# Uses Ollama for embeddings (nomic-embed-text by default) and for answers (OLLAMA_MODEL). Run: ollama pull nomic-embed-text

require "dotenv/load"
require "faraday"
require "pgvector"
require "sequel"
require "langchain"

unless ENV["DATABASE_URL"]
  puts "Set DATABASE_URL in .env (postgres://user:pass@host:5432/dbname)."
  puts "In PostgreSQL run: CREATE EXTENSION vector;"
  exit 1
end

url = ENV["OLLAMA_URL"] || "http://localhost:11434"
chat_model = ENV["OLLAMA_MODEL"] || "llama3.2"
embed_model = ENV["OLLAMA_EMBED_MODEL"] || "nomic-embed-text" # chat models (e.g. qwen3:0.6b) don't support embeddings

llm = Langchain::LLM::Ollama.new(
  url: url,
  default_options: {
    chat_model: chat_model,
    embedding_model: embed_model,
    completion_model: chat_model
  }
)
puts "Using Ollama: #{url} (chat: #{chat_model}, embed: #{embed_model})"

client = Langchain::Vectorsearch::Pgvector.new(
  url: ENV["DATABASE_URL"],
  index_name: "langchain_demo_docs",
  llm: llm
)

puts "Creating pgvector schema (table + index)..."
client.create_default_schema

puts "Adding texts to the store..."
client.add_texts(texts: [
  "Return policy: returns within 14 days with receipt. Item must be in original packaging.",
  "Shipping in the US: 3–7 business days. Rates from $5.",
  "Support hours: Mon–Fri 9am–6pm EST. Email: support@example.com."
])

question = "How do I return a product and within what time?"
puts "\nQuestion: #{question}\n\n"

answer = client.ask(question: question)
text = answer.respond_to?(:chat_completion) ? answer.chat_completion : (answer.respond_to?(:completion) ? answer.completion : answer.to_s)
puts "Answer (RAG):"
puts text
puts "\nDone. For a clean re-run, drop the table or use a different index_name."
