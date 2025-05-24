package peersim.chord;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.math.BigInteger;
import java.util.*;

public class TreeExporter {

  public static void exportReversePathTreesForAllNodes(int maxPathLength, int size, String folder,
      BigInteger filterNode) throws IOException {
    Map<BigInteger, TreeNode> trees = new HashMap<>();

    for (int j = 0; j < size; j++) {
      if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty())
        continue;

      List<BigInteger> path = ChordProtocol.path[j];
      if (filterNode != null && !path.contains(filterNode))
        continue;
      if (path.size() < 2)
        continue;

      BigInteger leaf = path.get(path.size() - 1);

      TreeNode root = trees.computeIfAbsent(leaf, TreeNode::new);
      List<BigInteger> reversedPath = new ArrayList<>(path);
      Collections.reverse(reversedPath);
      reversedPath.remove(0);
      root.addPath(reversedPath);
    }

    String treeDir = folder + "/trees";
    File dir = new File(treeDir);
    if (!dir.exists())
      dir.mkdirs();

    for (Map.Entry<BigInteger, TreeNode> entry : trees.entrySet()) {
      TreeNode tree = entry.getValue();

      String filename;

      if (filterNode != null) {
        filename = String.format("%s/tree_to_%s.dot", treeDir, filterNode.toString());
      } else {
        filename = String.format("%s/all_tree_nodes.dot", treeDir);
      }

      try (FileWriter writer = new FileWriter(filename)) {
        writer.write("digraph G {\n");
        tree.toDot(writer, null);
        writer.write("}\n");
      }
    }
  }

  public static void exportPathsFromNode(int maxPathLength, int size, BigInteger rootNode, String folder)
      throws IOException {
    TreeNode rootTree = new TreeNode(rootNode);

    for (int j = 0; j < size; j++) {
      if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty())
        continue;

      List<BigInteger> path = ChordProtocol.path[j];
      if (!path.get(0).equals(rootNode))
        continue;

      List<BigInteger> reversedPath = new ArrayList<>(path);
      reversedPath.remove(0);
      rootTree.addPath(reversedPath);
    }

    String treeDir = folder + "/trees";
    File dir = new File(treeDir);
    if (!dir.exists())
      dir.mkdirs();

    String filename = String.format("%s/tree_from_%s.dot", treeDir, rootNode.toString());
    try (FileWriter writer = new FileWriter(filename)) {
      writer.write("digraph G {\n");
      rootTree.toDot(writer, null);
      writer.write("}\n");
    }
  }

  public static void exportPathSizeComparison(
      BigInteger filterNode,
      int ogSize,
      int size,
      String folder) throws IOException {
    int smallerCount = 0;
    int greaterOrEqualCount = 0;

    for (int j = 0; j < size; j++) {
      if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty())
        continue;

      List<BigInteger> path = ChordProtocol.path[j];

      if (filterNode != null && !path.contains(filterNode))
        continue;

      BigInteger firstNodeId = path.get(0);

      if (firstNodeId.compareTo(BigInteger.valueOf(ogSize)) < 0) {
        smallerCount++;
      } else {
        greaterOrEqualCount++;
      }
    }

    String outputDir = folder + "/analysis";
    File dir = new File(outputDir);
    if (!dir.exists())
      dir.mkdirs();

    String filename;
    if (filterNode != null) {
      filename = String.format("%s/path_size_comparison_through_%s.txt", outputDir, filterNode.toString());
    } else {
      filename = String.format("%s/path_size_comparison_all_nodes.txt", outputDir);
    }

    try (FileWriter writer = new FileWriter(filename)) {
      if (filterNode != null) {
        writer.write(String.format("Análise de caminhos que passam pelo nó %s\n", filterNode));
      } else {
        writer.write("Análise de todos os caminhos\n");
      }
      writer.write(String.format(
          "Total de caminhos que passam pelo nó %s: %d | Antigos: %d; Novos: %d\n\n",
          filterNode,
          (smallerCount + greaterOrEqualCount),
          smallerCount,
          greaterOrEqualCount
        )
      );
    }

    System.out.println("Arquivo gerado em: " + filename);
  }

  public static class TreeNode {
    BigInteger id;
    List<TreeNode> children = new ArrayList<>();

    public TreeNode(BigInteger id) {
      this.id = id;
    }

    public TreeNode getOrCreateChild(BigInteger childId) {
      for (TreeNode child : children) {
        if (child.id.equals(childId))
          return child;
      }
      TreeNode newChild = new TreeNode(childId);
      children.add(newChild);
      return newChild;
    }

    public void addPath(List<BigInteger> path) {
      TreeNode current = this;
      for (BigInteger id : path) {
        current = current.getOrCreateChild(id);
      }
    }

    public void toDot(FileWriter writer, BigInteger parent) throws IOException {
      if (parent != null) {
        writer.write("  \"" + parent + "\" -> \"" + id + "\";\n");
      }
      for (TreeNode child : children) {
        child.toDot(writer, id);
      }
    }
  }
}
