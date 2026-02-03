#!/usr/bin/env ruby
# frozen_string_literal: true

# Article, section 4 — Quick start: OpenAI.
# Simple chat with OpenAI. Requires OPENAI_API_KEY in .env.

require "dotenv/load"
require "langchain"

unless ENV["OPENAI_API_KEY"]
  puts "Set OPENAI_API_KEY in .env (copy from .env.example)."
  exit 1
end

llm = Langchain::LLM::OpenAI.new(api_key: ENV["OPENAI_API_KEY"])

puts "Sending request to OpenAI..."
response = llm.chat(messages: [
  { role: "user", content: "Hi! Reply in one short sentence: what can you do?" }
])

puts "\nResponse:"
puts response.chat_completion
if response.respond_to?(:prompt_tokens) && response.respond_to?(:completion_tokens)
  puts "\n(tokens: prompt=#{response.prompt_tokens}, completion=#{response.completion_tokens})"
end
