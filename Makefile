
.PHONY: app

app:
	docker-compose up

app-build:
	docker-compose build

app-bash:
	docker-compose run --rm --remove-orphans sinatra bash

app-console:
	docker-compose run --rm --remove-orphans sinatra bash -c "./bin/console"
