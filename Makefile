TEST_IMAGE     := dotfiles_test_image
TEST_CONTAINER := dotfiles_test_container
DOTFILES  := dotfiles-v4
USER := tona0516

.PHONY: install
install:
	./install.sh

.PHONY: brew-bundle
brew-bundle:
	brew bundle

.PHONY: docker-build
docker-build:
	docker build -t $(TEST_IMAGE) .

.PHONY: docker-run
docker-run: docker-build
	docker rm -vf $(TEST_CONTAINER)
	docker run -itd --name $(TEST_CONTAINER) $(TEST_IMAGE)
	docker cp . $(TEST_CONTAINER):/home/$(USER)/$(DOTFILES)
	docker exec -it -u 0 $(TEST_CONTAINER) chown -R $(USER):$(USER) /home/$(USER)/$(DOTFILES)

.PHONY: docker-exec
docker-exec:
	docker exec -it $(TEST_CONTAINER) env TERM=xterm-256color /usr/bin/zsh

.PHONY: test
test: docker-run docker-exec
