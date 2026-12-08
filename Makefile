ifneq ($(shell command -v docker 2>/dev/null),)
    ENGINE := docker
    VOL_FLAGS := -v "$(CURDIR):/data" -u $(shell id -u):$(shell id -g)
else ifneq ($(shell command -v podman 2>/dev/null),)
    ENGINE := podman
    VOL_FLAGS := -v "$(CURDIR):/data:Z"
else
    $(error "Container engine (docker or podman) not found")
endif

PANDOC := $(ENGINE) run --rm $(VOL_FLAGS) pandoc/latex:latest
PORT ?= 8000

PDF_OUT := assets/Jose_De_La_Vega_CV.pdf
HTML_OUT := index.html

.PHONY: all build html pdf serve clean

all: build

build: $(HTML_OUT) $(PDF_OUT)

$(HTML_OUT): cv/cv.md template.html
	$(PANDOC) cv/cv.md --template=template.html -o $(HTML_OUT)

$(PDF_OUT): cv/cv.md
	$(PANDOC) cv/cv.md -o $(PDF_OUT) -V geometry:margin=0.65in -V fontsize=10pt -V colorlinks=true

html: $(HTML_OUT)

pdf: $(PDF_OUT)

serve: build
	python3 -m http.server $(PORT)

clean:
	rm -f $(HTML_OUT) $(PDF_OUT)