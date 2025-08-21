# COMMANDS TO RUN THE FILES : make clean
#			 				  make run
#			 			


a.out: lex.yy.o y.tab.o TinyC3_22CS10050_22CS10019_translator.o
	g++ lex.yy.o y.tab.o TinyC3_22CS10050_22CS10019_translator.o

lex.yy.c: TinyC3_22CS10050_22CS10019.l y.tab.h TinyC3_22CS10050_22CS10019_translator.h
	flex TinyC3_22CS10050_22CS10019.l

y.tab.c y.tab.h: TinyC3_22CS10050_22CS10019.y
	yacc -d TinyC3_22CS10050_22CS10019.y  	

TinyC3_22CS10050_22CS10019_translator.o: TinyC3_22CS10050_22CS10019_translator.h TinyC3_22CS10050_22CS10019_translator.cxx
	g++ -c TinyC3_22CS10050_22CS10019_translator.h
	g++ -c TinyC3_22CS10050_22CS10019_translator.cxx

lex.yy.o: lex.yy.c
	g++ -c lex.yy.c

y.tab.o: y.tab.c
	g++ -c y.tab.c

run: a.out TinyC3_22CS10050_22CS10019_test1.c TinyC3_22CS10050_22CS10019_test2.c TinyC3_22CS10050_22CS10019_test3.c TinyC3_22CS10050_22CS10019_test4.c TinyC3_22CS10050_22CS10019_test5.c
	@echo "Running test 1"
	./a.out < TinyC3_22CS10050_22CS10019_test1.c > TinyC3_22CS10050_22CS10019_quads1.out
	@echo "Output written to TinyC3_22CS10050_22CS10019_quads1.out\n"

	@echo "Running test 2"
	./a.out < TinyC3_22CS10050_22CS10019_test2.c > TinyC3_22CS10050_22CS10019_quads2.out
	@echo "Output written to TinyC3_22CS10050_22CS10019_quads2.out\n"

	@echo "Running test 3"
	./a.out < TinyC3_22CS10050_22CS10019_test3.c > TinyC3_22CS10050_22CS10019_quads3.out
	@echo "Output written to TinyC3_22CS10050_22CS10019_quads3.out\n"

	@echo "Running test 4"
	./a.out < TinyC3_22CS10050_22CS10019_test4.c > TinyC3_22CS10050_22CS10019_quads4.out
	@echo "Output written to TinyC3_22CS10050_22CS10019_quads4.out\n"

	@echo "Running test 5"
	./a.out < TinyC3_22CS10050_22CS10019_test5.c > TinyC3_22CS10050_22CS10019_quads5.out
	@echo "Output written to TinyC3_22CS10050_22CS10019_quads5.out\n"

	@echo "Running test 6"
	./a.out < TinyC3_22CS10050_22CS10019_test6.c > TinyC3_22CS10050_22CS10019_quads6.out
	@echo "Output written to TinyC3_22CS10050_22CS10019_quads6.out\n"

clean:
	-rm a.out lex.yy.* *.o y.tab.* *.h.gch