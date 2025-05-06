package peersim.chord;
import java.io.FileWriter;
import java.io.IOException;
import java.math.BigInteger;
import java.util.*;

public class TreeExporter {
  public static void exportReversePathTreesForAllNodes(int maxPathLength, int size, String folder) throws IOException {
    Map<BigInteger, TreeNode> trees = new HashMap<>();

    for (int j = 0; j < size; j++) {
      if (ChordProtocol.path[j] == null || ChordProtocol.path[j].isEmpty()) continue;

      List<BigInteger> path = ChordProtocol.path[j];
      if (path.size() < 2) continue;

      BigInteger leaf = path.get(path.size() - 1);

      TreeNode root = trees.computeIfAbsent(leaf, TreeNode::new);
      List<BigInteger> reversedPath = new ArrayList<>(path);
      Collections.reverse(reversedPath);
      reversedPath.remove(0);
      root.addPath(reversedPath);
    }

    for (Map.Entry<BigInteger, TreeNode> entry : trees.entrySet()) {
      BigInteger leafNode = entry.getKey();
      TreeNode tree = entry.getValue();

      String filename = String.format("%stree_node_%s.dot", folder, leafNode.toString());
      try (FileWriter writer = new FileWriter(filename)) {
        writer.write("digraph G {\n");
        tree.toDot(writer, null);
        writer.write("}\n");
      }
    }
  }

  // Classe interna para representar os nós da árvore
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
