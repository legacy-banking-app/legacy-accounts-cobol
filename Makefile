.PHONY: compile run clean

compile:
	cobc -x -free programs/ACCTPROC.CBL -o bin/ACCTPROC
	cobc -x -free programs/ACCTBAL.CBL  -o bin/ACCTBAL
	cobc -x -free programs/ACCTOPEN.CBL -o bin/ACCTOPEN
	cobc -x -free programs/ACCTVAL.CBL  -o bin/ACCTVAL

run:
	./bin/ACCTPROC

clean:
	rm -f bin/* *.lst *.o
