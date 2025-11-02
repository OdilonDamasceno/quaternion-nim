.PHONY: all

MAINFILE:=src/main.nim
OUTFILE:=build/cube

all:
	nim compile -o:$(OUTFILE) -d:nimDebugDlOpen -d:release --run $(MAINFILE)

clean:
	rm -f $(OUTFILE)
