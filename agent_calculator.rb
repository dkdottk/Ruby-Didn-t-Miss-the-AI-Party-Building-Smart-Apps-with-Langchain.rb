#!/usr/bin/env ruby
# frozen_string_literal: true

# Article, section 4 — Simple agent with a tool.
# Assistant with calculator: the model decides when to call the tool.
# Run: bundle exec ruby agent_calculator.rb [--ollama]
#   --ollama — use Ollama instead of OpenAI (otherwise OPENAI_API_KEY is required).

require "dotenv/load"
require "faraday"
require "langchain"

use_ollama = ARGV.include?("--ollama")

if use_ollama
  url = ENV["OLLAMA_URL"] || "http://localhost:11434"
  model = ENV["OLLAMA_MODEL"] || "llama3.2"
  llm = Langchain::LLM::Ollama.new(url: url, default_options: { chat_model: model })
  puts "Using Ollama: #{url} (model: #{model})"
else
  unless ENV["OPENAI_API_KEY"]
    puts "Set OPENAI_API_KEY in .env or run with --ollama."
    exit 1
  end
  llm = Langchain::LLM::OpenAI.new(api_key: ENV["OPENAI_API_KEY"])
  puts "Using OpenAI"
end

assistant = Langchain::Assistant.new(
  llm: llm,
  instructions: "You are a helpful assistant. Use the calculator for math. Reply briefly.",
  tools: [Langchain::Tool::Calculator.new]
)

question = "What is (123 * 45) + 678? Reply with a single number."
puts "\nQuestion: #{question}\n\n"

assistant.add_message_and_run!(content: question)

last = assistant.messages.last
content = last.respond_to?(:content) ? last.content : (last[:content] || last["content"] || last.to_s)
puts "Assistant response:"
puts content
puts "\n(total messages in thread: #{assistant.messages.size})"
