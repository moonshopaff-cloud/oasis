FROM denoland/deno:alpine-1.45.5

WORKDIR /app

COPY ../../edge/functions ./functions

RUN deno cache functions/**/*.ts

EXPOSE 9000

CMD ["deno", "task", "start"]
