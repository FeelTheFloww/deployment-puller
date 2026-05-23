FROM docker:cli

COPY watcher.sh /watcher.sh
RUN chmod +x /watcher.sh

CMD ["/watcher.sh"]
