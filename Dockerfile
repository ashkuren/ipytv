FROM python:3.9-slim

RUN mkdir -p /app

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# Copy project files
COPY pyproject.toml /app/
COPY README_pypi.md /app/
COPY ./ipytv /app/ipytv
COPY ./tests /app/tests
COPY ./scripts /app/scripts

WORKDIR /app

# Install dependencies using uv
RUN uv sync --extra test

# Create symlinks for entrypoints
RUN ln -s /app/scripts/test.sh /usr/bin/runtest && \
    ln -s /app/scripts/lint.sh /usr/bin/runlint

ENTRYPOINT [ "/app/scripts/test.sh" ]
