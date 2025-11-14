FROM elixir:1.17-alpine

# Install build dependencies
RUN apk add --no-cache build-base git postgresql-client

# Install hex and rebar
RUN mix local.hex --force && \
    mix local.rebar --force

# Set working directory
WORKDIR /app

# Install Phoenix
RUN mix archive.install hex phx_new --force

# Copy mix files
COPY mix.exs mix.lock ./

# Install dependencies
RUN mix deps.get

# Copy application code
COPY . .

# Compile the project
RUN mix deps.compile

# Expose port
EXPOSE 8080

# Default command
CMD ["mix", "phx.server"]
