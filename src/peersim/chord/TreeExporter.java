package peersim.chord;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.math.BigInteger;
import java.util.*;

public class TreeExporter {

  public static void exportReversePathTreesForAllNodes(int maxPathLength, int size, String folder, BigInteger filterNode) throws IOException {
    Map<BigInteger, TreeNode> trees = new HashMap<>();

    for (int j = 0; j < size; j++) {
      if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty()) continue;

      List<BigInteger> path = ChordProtocol.path[j];
      if (filterNode != null && !path.contains(filterNode)) continue;
      if (path.size() < 2) continue;

      BigInteger leaf = path.get(path.size() - 1);

      TreeNode root = trees.computeIfAbsent(leaf, TreeNode::new);
      List<BigInteger> reversedPath = new ArrayList<>(path);
      Collections.reverse(reversedPath);
      reversedPath.remove(0);
      root.addPath(reversedPath);
    }

    String treeDir = folder + "/trees";
    File dir = new File(treeDir);
    if (!dir.exists()) dir.mkdirs();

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

  public static void exportPathsFromNode(int maxPathLength, int size, BigInteger rootNode, String folder) throws IOException {
    TreeNode rootTree = new TreeNode(rootNode);

    for (int j = 0; j < size; j++) {
      if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty()) continue;

      List<BigInteger> path = ChordProtocol.path[j];
      if (!path.get(0).equals(rootNode)) continue;

      List<BigInteger> reversedPath = new ArrayList<>(path);
      reversedPath.remove(0); // remove a raiz
      rootTree.addPath(reversedPath);
    }

    String treeDir = folder + "/trees";
    File dir = new File(treeDir);
    if (!dir.exists()) dir.mkdirs();

    String filename = String.format("%s/tree_from_%s.dot", treeDir, rootNode.toString());
    try (FileWriter writer = new FileWriter(filename)) {
      writer.write("digraph G {\n");
      rootTree.toDot(writer, null);
      writer.write("}\n");
    }
  }

  // public static void exportPathsToNode(int maxPathLength, int size, BigInteger targetNode, String folder) throws IOException {
  //   TreeNode targetTree = new TreeNode(targetNode);

  //   for (int j = 0; j < size; j++) {
  //     if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty()) continue;

  //     List<BigInteger> path = ChordProtocol.path[j];
  //     if (!path.contains(targetNode)) continue;

  //     List<BigInteger> reversedPath = new ArrayList<>(path);
  //     Collections.reverse(reversedPath);

  //     targetTree.addPath(reversedPath);
  //   }

  //   File dir = new File(folder);
  //   if (!dir.exists()) dir.mkdirs();

  //   String filename = String.format("%s/tree_to_%s.dot", folder, targetNode.toString());
  //   try (FileWriter writer = new FileWriter(filename)) {
  //     writer.write("digraph G {\n");
  //     targetTree.toDot(writer, null);
  //     writer.write("}\n");
  //   }
  // }

  public static class TreeNode {
    BigInteger id;
    List<TreeNode> children = new ArrayList<>();

    public TreeNode(BigInteger id) {
      this.id = id;
    }

    public TreeNode getOrCreateChild(BigInteger childId) {
      for (TreeNode child : children) {
        if (child.id.equals(childId)) return child;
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
