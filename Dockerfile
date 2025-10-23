FROM alpine:edge

# Update package indexes and install PostgreSQL 17 with pgvector
RUN apk update && \
    apk add --no-cache \
        postgresql17 \
        postgresql17-client \
        postgresql17-contrib \
        postgresql-pgvector \
        su-exec

# Create data directory and set permissions
RUN mkdir -p /var/lib/postgresql/data && \
    chown -R postgres:postgres /var/lib/postgresql && \
    chmod 0700 /var/lib/postgresql/data

# Switch to postgres user
USER postgres

# Initialize PostgreSQL database
RUN initdb -D /var/lib/postgresql/data \
    --encoding=UTF8 \
    --locale=C \
    --username=postgres

# Configure PostgreSQL
RUN echo "host all all 0.0.0.0/0 md5" >> /var/lib/postgresql/data/pg_hba.conf && \
    echo "listen_addresses='*'" >> /var/lib/postgresql/data/postgresql.conf && \
    echo "unix_socket_directories = '/var/lib/postgresql'" >> /var/lib/postgresql/data/postgresql.conf

# Expose PostgreSQL port
EXPOSE 5432

# Set volume and working directory
WORKDIR /var/lib/postgresql
VOLUME ["/var/lib/postgresql/data"]

# Start PostgreSQL
CMD ["postgres", "-D", "/var/lib/postgresql/data", "-c", "unix_socket_directories=/var/lib/postgresql"]

