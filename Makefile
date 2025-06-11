.PHONY: all clean doc compile

PEERSIM_JARS=""
LIB_JARS=`find -L lib/ -name "*.jar" | tr [:space:] :`

bash:
	docker compose down --remove-orphans && docker compose run app

compile:
	mkdir -p classes
	javac -sourcepath src -classpath $(LIB_JARS):$(PEERSIM_JARS) -d classes -encoding UTF-8 `find -L -name "*.java"`
exp:
	bundle exec ruby set_dynamic.rb 0 $(network) add 0 && \
	java -Xmx4g -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg
dynamic_exp:
	bundle exec ruby set_dynamic.rb 1 $(network) $(op) $(amount) && \
	java -Xmx4g -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg
fixed_dynamic_exp:
	bundle exec ruby set_dynamic.rb 1 $(network) add 10 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg && \
	bundle exec ruby set_dynamic.rb 1 $(network) add 20 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg && \
	bundle exec ruby set_dynamic.rb 1 $(network) add 30 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg && \
	bundle exec ruby set_dynamic.rb 1 $(network) remove 10 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg && \
	bundle exec ruby set_dynamic.rb 1 $(network) remove 20 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg && \
	bundle exec ruby set_dynamic.rb 1 $(network) remove 30 && \
	java -cp $(LIB_JARS):$(PEERSIM_JARS):classes peersim.Simulator example/test_$(network)_nodes_30_exp.cfg
chord:
	make compile && make run
generate_charts:
	bundle exec ruby gen_percentages.rb && \
	bundle exec ruby amount.rb -sall && \
	bundle exec ruby gen_charts.rb
generate_charts_filtered:
	bundle exec ruby gen_percentages.rb -n$(network) && \
	bundle exec ruby amount.rb -n$(network) -s$(seed) && \
	bundle exec ruby gen_charts.rb -n$(network)
generate_regression:
	bundle exec ruby gen_charts.rb -n$(network) --start_level=$(start_level) --end_level=$(end_level)
all:
	make chord && make generate_charts
