context: context.o
		gcc -o $@ $^
context.o :	context.c context.h 
				gcc -g -c $< 
	 
lean:
	rm  context *.o
	
	