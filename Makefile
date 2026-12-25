# Lab 1: system calls of git add, git commit and git push. Results are in logs/.
strace:
	./strace.sh

# strace is Linux-only; on macOS this runs the strace target in a container.
IMAGE = oslabs-strace-git

strace-docker:
	printf 'FROM ubuntu:24.04\nRUN apt-get update && apt-get install -y --no-install-recommends %s\n' \
	  "git strace make ca-certificates" | docker build -q -t $(IMAGE) -
	docker run --rm -v "$(CURDIR)":/src -w /src $(IMAGE) make strace

.PHONY: strace strace-docker
