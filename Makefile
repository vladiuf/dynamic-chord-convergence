.PHONY: all clean doc compile

PEERSIM_JARS=""
LIB_JARS=`find -L lib/ -name "*.jar" | tr [:space:] :`

compile:
	mkdir -p classes
	javac -sourcepath src -classpath $(LIB_JARS):$(PEERSIM_JARS) -d classes `find -L -name "*.java"`

run:
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/PGC.cfg

run_chord:
	make compile && make run

run_all:
	make compile && make run && ruby amount.rb && ruby gen_charts.rb

run_generate_charts:
	ruby amount.rb && ruby gen_charts.rb