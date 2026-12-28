FROM swipl:latest
WORKDIR /app
COPY . .
EXPOSE 8000
CMD ["swipl", "server.pl"]