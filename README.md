# Chord DHT Convergence Analysis

[![Java](https://img.shields.io/badge/Java-8+-orange.svg)](https://www.oracle.com/java/)
[![Ruby](https://img.shields.io/badge/Ruby-2.7+-red.svg)](https://www.ruby-lang.org/)
[![PeerSim](https://img.shields.io/badge/PeerSim-1.0.5-blue.svg)](https://peersim.sourceforge.net/)
[![Docker](https://img.shields.io/badge/Docker-Ready-blue.svg)](https://www.docker.com/)

## About

**Computer Science Graduation Project** at UFABC under the supervision of Prof. Dr. Vladimir E. M. Rocha.

This project analyzes **convergence of searches and node replication based on hops** in the Chord protocol using the PeerSim simulator. The implementation is adapted from the [original PeerSim Chord implementation](https://peersim.sourceforge.net/code/chord.tar.gz).

### Key Features

- 🔍 **Search Convergence Analysis**: Study how searches converge in Chord DHT networks
- 📊 **Path Distribution Analysis**: Analyze distribution of lookup paths across network hops
- 🔄 **Dynamic Network Support**: Simulate node additions and removals
- 📈 **Visualization Tools**: Generate charts and regression analysis
- 🐳 **Docker Support**: Containerized environment for reproducible experiments

## Prerequisites

### System Requirements
- **Java 8+** - For running PeerSim simulations
- **Ruby 2.7+** - For data analysis and chart generation
- **Bundler** - Ruby dependency management
- **Docker & Docker Compose** (recommended) - For containerized execution

### Dependencies
- PeerSim JARs and libraries in `lib/` directory
- Ruby gems (automatically managed via Bundler)

## Quick Start with Docker

### 1. Build the Docker Image
```bash
docker compose build
```

### 2. Start Interactive Shell
```bash
make bash
```
*Alternative: `docker compose down --remove-orphans && docker compose run app`*

Once inside the Docker container, you can execute all the commands described below.

## Usage Guide

### Setup Commands

#### Compile the Project
```bash
make compile
```

#### Install Ruby Dependencies
```bash
bundle install
```

### Simulation Commands

#### Basic Experiment
Run a standard Chord DHT simulation:
```bash
make exp network=<network_size>
```

**Example:**
```bash
make exp network=50000
```

#### Custom Dynamic Experiment
Execute a dynamic experiment with configurable network operations:

```bash
make dynamic_exp network=<network_size> op=<operation> amount=<percentage>
```

**Parameters:**
- `network`: Network size (number of nodes)
- `op`: Operation type (`add` or `remove`)
- `amount`: Percentage of nodes to add/remove

**Example:**
```bash
make dynamic_exp network=50000 op=add amount=20
```

#### Fixed Dynamic Experiment
Run a predefined sequence of dynamic operations (add/remove 10%, 20%, 30%):

```bash
make fixed_dynamic_exp network=<network_size>
```

### Analysis & Visualization

#### Generate All Charts
Create comprehensive visualizations from simulation results:
```bash
make generate_charts
```

#### Generate Filtered Charts
Create charts for specific network configurations:
```bash
make generate_charts_filtered network=<network_size> seed=<seed_value>
```

**Parameters:**
- `seed`: Use specific seed number (e.g., `1234567890`) or `all` for all available seeds

**Example:**
```bash
make generate_charts_filtered network=50000 seed=all
```

#### Generate Linear Regression Analysis
Create regression analysis within a specified range:
```bash
make generate_regression network=<network_size> start_level=<start> end_level=<end>
```

**Example:**
```bash
make generate_regression network=50000 start_level=8 end_level=15
```

## Output File Formats

### 📄 `output2.txt` - Raw Simulation Output
Contains the raw output from PeerSim Chord simulation.

**Format:**
```
Path Distribution:
Size <path_length> - <count>
...

HOP: <hop_level>
NODE <node_id> <path_count>
END_HOP <hop_level>
```

**Example:**
```
HOP: 2
NODE 2889 4846
END_HOP 2
```
*Interpretation: At hop level 2, node ID 2889 handles 4846 paths*

### 📊 `generated_output6.txt` - Experiment Consolidation
Consolidates a specific experiment by selecting the top N nodes per level. Processes `output2.txt` files.

**Format:**
```
TOTAL <total_path_count>
NODES <total_node_count>
PER <top_n> <selected_paths> <selected_nodes>
```

**Example:**
```
TOTAL 4926
NODES 67
PER 9 3985 9
```
*Interpretation: Selecting top 9 nodes per level, totaling 3985 paths (out of 4926 total) with 9 nodes selected (out of 67 total)*

> **Note:** Selected count may be lower than target if the level doesn't contain enough nodes.
> Example: `PER 9 4993 6` (only 6 nodes available)

### 📈 `amount_ruby_<network_size>.txt` - Network Size Consolidation
Consolidates all experiments for a specific network size. Processes `generated_output6.txt` files.

**Format:**
```
PER <top_n> <average_paths>
NODES <average_nodes>
TOTAL <average_total_paths>
```

**Example:**
```
PER 10 889.2489795918367
NODES 37.3795918367347
TOTAL 953.4448979591837
```
*Interpretation: Selecting top 10 nodes results in an average of 889.24 paths, with 37.37 average total nodes and 953.44 average total paths per level*

## Advanced Features

### 🌳 TreeExporter.java - Graph Visualization
The `TreeExporter.java` class generates `.dot` files in digraph format for visualizing path graphs from PeerSim simulations.

#### `exportReversePathTreesForAllNodes` Function
**Graph Generation:**
```java
public static void exportReversePathTreesForAllNodes(
  int size, String folder, BigInteger filterNode
)
```

**Parameters:**
- `size`: Network size
- `folder`: Output directory (auto-generated when called from `TrafficGenerator.java`)
- `filterNode`: Optional node ID filter (use `null` for complete simulation graph)

> ⚠️ **Warning**: Use filtering for large networks to avoid excessive file sizes

**Visualization:** Use [GraphvizOnline](https://dreampuf.github.io/GraphvizOnline) to visualize generated `.dot` files.

**Example Output:**
```dot
digraph G {
  21 -> 20;
  20 -> 15;
  20 -> 19;
}
```

#### `exportPathSizeComparison` Function
**Dynamic Network Path Analysis:**
```java
public static void exportPathSizeComparison(
    BigInteger filterNode,
    int ogSize,
    int size,
    String folder)
```

**Parameters:**
- `filterNode`: Target node ID for path filtering
- `ogSize`: Original network size
- `size`: Current network size (after add/remove operations)
- `folder`: Output directory

---

## Configuration Parameters

### Additional Configuration Options
All parameters below are independent with default value zero. They have no effect when set to default values.

| Parameter | Description | Usage |
|-----------|-------------|-------|
| `random_targets` | Number of random lookup targets | Controls simulation complexity |
| `path_append` | Additional path array size | Auto-managed by `dynamic_exp` |
| `min_index` | Minimum node ID threshold | Filters paths by node ID range |

### Parameter Examples

**`min_index` Usage:**
For a 50,000-node simulation with 20% addition:
- If `min_index = 55000`
- Only paths through node ID range `[55000, 60000)` are considered
- Useful for analyzing newly added nodes in dynamic scenarios

## Project Structure

```
chord_convergence/
├── src/peersim/chord/          # Core Chord implementation
│   ├── ChordProtocol.java      # Main Chord protocol logic
│   ├── TrafficGenerator.java   # Simulation traffic generation
│   ├── ChordInitializer.java   # Node initialization
│   └── TreeExporter.java       # Graph visualization tools
├── example/                    # Configuration files
├── lib/                        # PeerSim JAR dependencies
├── 1/, 50/, example/          # Results directories
├── Makefile                    # Build and run commands
├── Dockerfile                  # Docker configuration
└── *.rb                       # Ruby analysis scripts
```

## Research Applications

This simulator is particularly useful for:

- **DHT Research**: Studying distributed hash table behavior
- **Network Convergence**: Analyzing how lookups converge in P2P networks
- **Dynamic Networks**: Understanding node churn effects
- **Path Analysis**: Studying routing path characteristics
- **Performance Evaluation**: Measuring lookup efficiency

## Example Workflows

### Basic Analysis Workflow
```bash
# 1. Run experiment with 50K nodes
make exp network=50000

# 2. Generate analysis charts
make generate_charts_filtered network=50000 seed=all

# 3. Create filtered analysis for specific seed
make generate_charts_filtered network=50000 seed=1234567890
```

### Dynamic Network Analysis
```bash
# 1. Run network with 20% node addition
make dynamic_exp network=50000 op=add amount=20

# 2. Run network with 15% node removal
make dynamic_exp network=50000 op=remove amount=15
```

### Generate Regression Charts
```bash
make generate_regression network=50000 start_level=8 end_level=15
```

## License & Citation

This project is adapted from the [PeerSim Chord implementation](https://peersim.sourceforge.net/code/chord.tar.gz).

If you use this code in your research, please cite:
```
Gabriel M. Alves, Vladimir E. M. Rocha. "Chord DHT Convergence Analysis Using PeerSim"
Computer Science Graduation Project, UFABC, 2025.
```

## Contact

- **Author**: Gabriel M. Alves
- **Supervisor**: Prof. Dr. Vladimir E. M. Rocha
- **Institution**: UFABC (Federal University of ABC)
- **Project Type**: Computer Science Graduation Project
