ARG RUBY_VERSION=3.4.5

FROM ruby:${RUBY_VERSION}-alpine

ENV TZ="Europe/Paris"

RUN adduser -g "ruby" -h "/home/ruby" -s "/dev/null" -D ruby

RUN apk add --no-cache build-base tzdata libc6-compat

WORKDIR /home/ruby/app

COPY ./*.gemspec .
# The gemspec lists bin/* as executables, so they must exist before building
COPY ./bin/* ./bin/
COPY ./lib/ ./lib

# Build the gem from the gemspec instead of committing a prebuilt .gem,
# so dependencies always match the upstream gemspec
RUN gem install bundler \
    && gem build linky_meter.gemspec \
    && gem install ./linky_meter-*.gem \
    && rm ./linky_meter-*.gem

RUN ln -s /home/ruby/app/bin/parser.sh /usr/local/bin/parser \
    && chmod +x /home/ruby/app/bin/parser.sh
RUN ln -s /home/ruby/app/bin/parserPower.sh /usr/local/bin/parserPower \
    && chmod +x /home/ruby/app/bin/parserPower.sh

RUN ln -s /home/ruby/app/bin/parserOffPeak.sh /usr/local/bin/parserOffPeak \
    && chmod +x /home/ruby/app/bin/parserOffPeak.sh

RUN ln -s /home/ruby/app/bin/server.sh /usr/local/bin/server \
    && chmod +x /home/ruby/app/bin/server.sh

COPY *.rb .

COPY ./entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
RUN mkdir /entrypoint.d

ENTRYPOINT ["/entrypoint.sh"]
#CMD ["id"]
