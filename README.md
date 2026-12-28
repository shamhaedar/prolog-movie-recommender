# Movie & Series Recommender System (SWI-Prolog)

An intelligent recommendation system built with **SWI-Prolog** using lists, recursion, and a modern web interface.

## Features
- Knowledge base of 170 movies and series (`database.pl`).
- Recursive matching and scoring engine (`main.pl`).
- Built-in SWI-Prolog HTTP API server (`server.pl`) with a glassmorphic web UI (`index.html`).

## How to Run

### Web Interface
```bash
swipl server.pl