# Demo: Langchain.rb

A small app to try the examples from the article **"Ruby Didn't Miss the AI Party: Building Smart Apps with Langchain.rb"** (see `article.md` in the repo root).

## Setup

```bash
cd demo
bundle install
cp .env.example .env
```

Edit `.env`: set `OPENAI_API_KEY` for OpenAI scripts; for Ollama set `OLLAMA_MODEL` to the model you pulled. For `agent_calculator.rb --ollama` to use the calculator tool, use a model that supports tools (e.g. `functiongemma`, `qwen3:0.6b`, `granite4:350m`); optionally set `OLLAMA_URL`. For RAG, set `DATABASE_URL`.

## Scripts

| Script | Article section | Description | Environment variables |
|--------|-----------------|-------------|------------------------|
| `chat_openai.rb` | 4 — Quick start | Simple chat with OpenAI | `OPENAI_API_KEY` |
| `chat_ollama.rb` | 4 — Local models | Chat via Ollama (models run locally) | `OLLAMA_URL`, `OLLAMA_MODEL` (e.g. `qwen2:0.5b`) |
| `agent_calculator.rb` | 4 — Simple agent | Assistant with calculator tool | `OPENAI_API_KEY` or `--ollama`, `OLLAMA_MODEL` (e.g. `qwen2:0.5b`) |
| `rag_demo.rb` | 5 — RAG | Query your "knowledge base" (pgvector), uses Ollama | `DATABASE_URL`, `OLLAMA_MODEL`; run `ollama pull nomic-embed-text` for embeddings |

## Running

```bash
# OpenAI
bundle exec ruby chat_openai.rb

# Ollama (run first: ollama serve, ollama pull llama3.2)
bundle exec ruby chat_ollama.rb

# Agent with calculator (OpenAI by default)
bundle exec ruby agent_calculator.rb

# Agent via Ollama
bundle exec ruby agent_calculator.rb --ollama

# RAG (requires PostgreSQL with pgvector, see below)
bundle exec ruby rag_demo.rb
```

## RAG and PostgreSQL (pgvector)

The `rag_demo.rb` script uses vector search in PostgreSQL.

Set `DATABASE_URL` in `.env` (see below). If you have PostgreSQL 17 + pgvector set up locally (e.g. via Homebrew):

- Database `langchain_demo` with `CREATE EXTENSION vector` is ready.
- In `.env` set (use your macOS username if different):
  ```bash
  DATABASE_URL=postgres://danylo@localhost:5432/langchain_demo
  ```
- Run: `bundle exec ruby rag_demo.rb`.

**Otherwise**, set up from scratch:

1. Install the [pgvector](https://github.com/pgvector/pgvector) extension for PostgreSQL.
2. Create a database and enable the extension:

   ```sql
   CREATE DATABASE langchain_demo;
   \c langchain_demo
   CREATE EXTENSION vector;
   ```

3. Set the connection string in `.env`:

   ```
   DATABASE_URL=postgres://user:password@localhost:5432/langchain_demo
   ```

4. Run: `bundle exec ruby rag_demo.rb`.

On each run the script recreates the schema and adds texts. For a clean run, drop the table or use a different database / `index_name`.
