
MASTER = trucksim_disagg.pdf
MDFILES := Home.md Limitations.md  Discretization.md Selection.md

all: $(MASTER)
	@ make clean
	
$(MASTER): $(MDFILES)
	@echo Building $@
	@pandoc -R $(MDFILES) -o $@
	
	
clean:
	@ rm -f *.aux *.lof *.log *.lot *.toc Rplots.pdf
	@ rm -f *.bbl *.blg *.dvi *.out
