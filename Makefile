SHELL := /bin/bash
SUBJECT ?= user:alice
DOCUMENT ?= document:roadmap
RELATION ?= viewer

.PHONY: create-store apply-model seed check list-docs clean

create-store:
	./scripts/create-store.sh

apply-model: model.json
	./scripts/apply-model.sh

seed: data/tuples.json
	./scripts/seed-tuples.sh

check:
	USER=$(SUBJECT) DOCUMENT=$(DOCUMENT) RELATION=$(RELATION) ./scripts/check-access.sh

list-docs:
	USER=$(SUBJECT) RELATION=$(RELATION) OBJECT_TYPE=document ./scripts/list-objects.sh

clean:
	rm -f store.id .openfga-model
