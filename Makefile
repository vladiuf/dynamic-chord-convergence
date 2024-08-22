.PHONY: all clean doc compile

PEERSIM_JARS=""
LIB_JARS=`find -L lib/ -name "*.jar" | tr [:space:] :`

compile:
	mkdir -p classes
	javac -sourcepath src -classpath $(LIB_JARS):$(PEERSIM_JARS) -d classes `find -L -name "*.java"`
run:
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/PGC.cfg
exp:
	bundle exec ruby set_dynamic.rb 0 $(size) add 0 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(size)_nodes_30_exp.cfg
dynamic_exp:
	bundle exec ruby set_dynamic.rb 1 $(size) $(op) $(amount) && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(size)_nodes_30_exp.cfg
chord:
	make compile && make run
generate_charts:
	bundle exec ruby gen_percentages.rb && \
	bundle exec ruby amount.rb && \
	bundle exec ruby gen_charts.rb
generate_charts_filtered:
	bundle exec ruby gen_percentages.rb -n$(network) && \
	bundle exec ruby amount.rb -n$(network) && \
	bundle exec ruby gen_charts.rb -n$(network)
all:
	make run_chord && make run_generate_charts
