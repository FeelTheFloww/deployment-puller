FROM docker:cli

RUN apk add --no-cache git

COPY watcher.sh /watcher.sh
RUN chmod +x /watcher.sh

CMD ["/watcher.sh"]
