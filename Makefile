.PHONY: app release

app:
	./scripts/build-app.sh

release:
	asc notarize barely
