# Name: YOUR NAME | SID: FA24_BCS_XXX
# makefile for the shell assignment (nothing to compile)
#   make                 - syntax-check both scripts and make them executable
#   make tar SID=FA24_BCS_123 - build FA24_BCS_123.tar (sources + makefile only)
#   make clean           - remove only the output .txt file(s) and the tar

SID ?= FA24_BCS_XXX
SCRIPTS = Q1a.sh Q1b.sh

all: check
	chmod +x $(SCRIPTS)
	@echo "Scripts are ready"

check:
	@for s in $(SCRIPTS); do bash -n $$s && echo "$$s: syntax OK"; done

tar: check
	tar -cvf $(SID).tar $(SCRIPTS) makefile

clean:
	rm -f $(SID).txt $(SID).tar

.PHONY: all check tar clean
