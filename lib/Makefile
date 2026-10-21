#TODO : Implement the Makefile
.PHONY: all clean

all: printk.o string.o rand.o

printk.o: printk.c
	$(GCC) $(CFLAG) -c printk.c -o printk.o

string.o: string.c
	$(GCC) $(CFLAG) -c string.c -o string.o

rand.o: rand.c
	$(GCC) $(CFLAG) -c rand.c -o rand.o

clean:
	rm -f printk.o string.o rand.o
