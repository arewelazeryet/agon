FROM alpine:3.22 AS runtime
ARG TARGETARCH
ARG BINARY_NAME

RUN apk add --no-cache ca-certificates sqlite-libs
WORKDIR /app
COPY dist/${TARGETARCH}/${BINARY_NAME} /usr/local/bin/${BINARY_NAME}

VOLUME /data
ENV APP_ADDR=0.0.0.0:6726
EXPOSE 6726
CMD ["agon"]
