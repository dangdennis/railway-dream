# OCaml Dream Web Application Template

A production-ready OCaml Dream web framework template for Railway deployment. This template includes server-side HTML rendering with Tailwind CSS and HTMX, perfect for building modern interactive web applications.

## ✨ Features

- **OCaml** with Dream web framework
- **Server-side HTML rendering** with Dream-HTML
- **Tailwind CSS** for styling
- **HTMX** for dynamic interactions
- **Docker** containerization for consistent deployment
- **Production-ready** configuration with optimized builds

## 🚀 One-Click Deploy

Deploy this template to Railway with a single click:

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.app/project?plugins=dream)

## 🛠 Local Development

### Prerequisites

- OCaml (install from [ocaml.org](https://ocaml.org/install))
- Opam package manager
- Dune build system

### Setup

1. Clone the repository:
```bash
git clone <your-repo-url>
cd railway-dream
```

2. Install dependencies:
```bash
opam install . --deps-only
```

3. Build the project:
```bash
dune build
```

4. Run the server:
```bash
dune exec app
```

The server will start on `http://localhost:8080`

### Development Commands

Use the provided Makefile for common tasks:

```bash
# Start development server
make dev

# Build the project
make build

# Run tests
make test
```

## 🐳 Docker

Build and run with Docker:

```bash
docker build -t dream-app .
docker run -p 8080:8080 dream-app
```

## 🧪 Testing

Run the test suite:

```bash
dune runtest
```

## 📁 Project Structure

```
├── bin/             # Executable entry point
├── lib/             # Main application code
│   ├── app.ml      # Web server and routes
│   └── dune        # Build configuration
├── test/           # Test files
├── Dockerfile      # Container configuration
├── Makefile        # Development commands
└── dune-project    # Project configuration
```

## 🔧 Configuration

The app is configured for Railway deployment with:

- Environment-based port configuration
- Production-optimized Docker builds
- Automatic dependency management with Opam

## 📚 Learn More

- [Dream Documentation](https://aantron.github.io/dream/)
- [OCaml Documentation](https://ocaml.org/docs)
- [Dune Documentation](https://dune.build/)
- [Railway Documentation](https://docs.railway.app)

## 📄 License

This template is available as open source under the terms of the [MIT License](LICENSE).
