FROM ubuntu:latest

RUN apt-get update && \
    apt-get install -y curl wget gnupg make bash python3 python3-pip python3-venv ruby-full openjdk-17-jdk

RUN gem install bundler

RUN python3 -m venv /venv && \
    /venv/bin/pip install --upgrade pip && \
    /venv/bin/pip install matplotlib numpy pycall

WORKDIR /app

COPY Gemfile Gemfile.lock ./

RUN bundle install

COPY . .

CMD ["bash", "-c", "source /venv/bin/activate && exec bash"]
