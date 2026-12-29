FROM debian:bookworm-slim

# fortune-mod + fortunes-min = quotes, cowsay = the cow, netcat-openbsd = tiny web server (nc -lN)
RUN apt-get update \
 && apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd \
 && rm -rf /var/lib/apt/lists/*

# fortune and cowsay install into /usr/games on Debian
ENV PATH="/usr/games:${PATH}"

# run as a non-root user
RUN useradd --create-home --uid 10001 wisecow
WORKDIR /app
COPY wisecow.sh /app/wisecow.sh
RUN chmod +x /app/wisecow.sh && chown -R wisecow:wisecow /app
USER 10001

EXPOSE 4499
CMD ["./wisecow.sh"]
