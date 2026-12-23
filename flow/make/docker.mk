# DOCKER=1: run the requested targets inside the toolchain image instead of natively.
# The project is mounted at its own path, so paths in logs and errors stay valid.
# Output goes to build/docker/, apart from native builds with other tool versions.

DOCKER_IMAGE ?= ghcr.io/tharakauj/rtl-tools:latest

ifeq ($(IN_DOCKER),1)

GOALS := $(or $(MAKECMDGOALS),help)

.PHONY: $(GOALS) docker_run
$(GOALS): docker_run
	@:

docker_run:
	@docker run --rm -i $$([ -t 0 ] && [ -t 1 ] && echo -t) --user $$(id -u):$$(id -g) \
		-v '$(ROOT):$(ROOT)' -w '$(ROOT)' $(DOCKER_IMAGE) \
		make $(GOALS) $(MAKEOVERRIDES) DOCKER=0 BUILD_DIR='$(BUILD_DIR)'

else

.PHONY: docker_image

##@ Docker (add DOCKER=1 to a target to run it in the image)

docker_image: ## Build the toolchain image locally instead of pulling it
	docker build -t $(DOCKER_IMAGE) $(FLOW_DIR)/docker

endif
