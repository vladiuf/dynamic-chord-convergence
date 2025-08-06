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
generate_charts_all:
	make generate_charts_filtered network=4000 seed=all && \
	make generate_charts_filtered network=5000 seed=all && \
	make generate_charts_filtered network=6000 seed=all && \
	make generate_charts_filtered network=40000 seed=all && \
	make generate_charts_filtered network=50000 seed=all && \
	make generate_charts_filtered network=60000 seed=all && \
	make generate_charts_filtered network=400000 seed=all && \
	make generate_charts_filtered network=500000 seed=all && \
	make generate_charts_filtered network=600000 seed=all && \
	make generate_charts_filtered network=800000 seed=all && \
	make generate_charts_filtered network=1000000 seed=all && \
	make generate_charts_filtered network=1200000 seed=all
generate_regression:
	bundle exec ruby gen_charts.rb -n$(network) --start_level=$(start_level) --end_level=$(end_level)
generate_regression_all:
	bundle exec ruby gen_charts.rb -n4000 --start_level=1 --end_level=4
	bundle exec ruby gen_charts.rb -n4000 --start_level=5 --end_level=9
	bundle exec ruby gen_charts.rb -n4000 --start_level=10 --end_level=12
	bundle exec ruby gen_charts.rb -n5000 --start_level=1 --end_level=4
	bundle exec ruby gen_charts.rb -n5000 --start_level=5 --end_level=9
	bundle exec ruby gen_charts.rb -n5000 --start_level=10 --end_level=12
	bundle exec ruby gen_charts.rb -n6000 --start_level=1 --end_level=4
	bundle exec ruby gen_charts.rb -n6000 --start_level=5 --end_level=9
	bundle exec ruby gen_charts.rb -n6000 --start_level=10 --end_level=12
	bundle exec ruby gen_charts.rb -n40000 --start_level=1 --end_level=6
	bundle exec ruby gen_charts.rb -n40000 --start_level=7 --end_level=11
	bundle exec ruby gen_charts.rb -n40000 --start_level=12 --end_level=16
	bundle exec ruby gen_charts.rb -n50000 --start_level=1 --end_level=6
	bundle exec ruby gen_charts.rb -n50000 --start_level=7 --end_level=11
	bundle exec ruby gen_charts.rb -n50000 --start_level=12 --end_level=16
	bundle exec ruby gen_charts.rb -n60000 --start_level=1 --end_level=6
	bundle exec ruby gen_charts.rb -n60000 --start_level=7 --end_level=11
	bundle exec ruby gen_charts.rb -n60000 --start_level=12 --end_level=16
	bundle exec ruby gen_charts.rb -n400000 --start_level=1 --end_level=7
	bundle exec ruby gen_charts.rb -n400000 --start_level=8 --end_level=14
	bundle exec ruby gen_charts.rb -n400000 --start_level=15 --end_level=19
	bundle exec ruby gen_charts.rb -n500000 --start_level=1 --end_level=7
	bundle exec ruby gen_charts.rb -n500000 --start_level=8 --end_level=14
	bundle exec ruby gen_charts.rb -n500000 --start_level=15 --end_level=19
	bundle exec ruby gen_charts.rb -n600000 --start_level=1 --end_level=7
	bundle exec ruby gen_charts.rb -n600000 --start_level=8 --end_level=14
	bundle exec ruby gen_charts.rb -n600000 --start_level=15 --end_level=19
	bundle exec ruby gen_charts.rb -n800000 --start_level=1 --end_level=7
	bundle exec ruby gen_charts.rb -n800000 --start_level=8 --end_level=15
	bundle exec ruby gen_charts.rb -n800000 --start_level=16 --end_level=19
	bundle exec ruby gen_charts.rb -n1000000 --start_level=1 --end_level=7
	bundle exec ruby gen_charts.rb -n1000000 --start_level=8 --end_level=15
	bundle exec ruby gen_charts.rb -n1000000 --start_level=16 --end_level=19
	bundle exec ruby gen_charts.rb -n1200000 --start_level=1 --end_level=7
	bundle exec ruby gen_charts.rb -n1200000 --start_level=8 --end_level=15
	bundle exec ruby gen_charts.rb -n1200000 --start_level=16 --end_level=19
all:
	make chord && make generate_charts
reg_all:
	make generate_regression network=6000 start_level=1 end_level=4
	make generate_regression network=6000 start_level=5 end_level=9
	make generate_regression network=6000 start_level=10 end_level=12
	make generate_regression network=6000 start_level=6 end_level=8
	make generate_regression network=6000 start_level=1 end_level=5
	make generate_regression network=6000 start_level=9 end_level=13
	make generate_regression network=6000 start_level=1 end_level=3
	make generate_regression network=6000 start_level=1 end_level=3
	make generate_regression network=6000 start_level=3 end_level=6
	make generate_regression network=6000 start_level=3 end_level=7
	make generate_regression network=6000 start_level=7 end_level=12
	make generate_regression network=6000 start_level=1 end_level=5
	make generate_regression network=6000 start_level=6 end_level=8
	make generate_regression network=6000 start_level=9 end_level=13
	make generate_regression network=6000 start_level=6 end_level=8
	make generate_regression network=6000 start_level=9 end_level=13