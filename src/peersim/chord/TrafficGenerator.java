/**
 *
 */
package peersim.chord;

import java.io.UnsupportedEncodingException;
import java.math.BigInteger;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileWriter; // Import the FileWriter class
import java.io.IOException; // Import the IOException class to handle errors
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import peersim.core.*;
import peersim.config.Configuration;
import peersim.edsim.EDSimulator;

/**
 * @author Andrea
 *
 */
public class TrafficGenerator implements Control {

  private static final String PAR_PROT = "protocol";

  private final int pid;

  private int executou = 0;

  private String folder = null;

  /**
   *
   */
  public TrafficGenerator(String prefix) {
    pid = Configuration.getPid(prefix + "." + PAR_PROT);
  }

  /*
   * (non-Javadoc)
   *
   * @see peersim.core.Control#execute()
   */
  public boolean execute() {
    if (0 == executou) {
      executou = 1;

      int size = Network.size();
      String keys = String.valueOf(1 + 2 * ChordProtocol.bidirectionalKeys);
      String random_keys = String.valueOf(ChordProtocol.random_targets);

      if (ChordProtocol.random_targets > 0) {
        keys = random_keys;
      }

      PrintWriter writer;

      try {
        writer = new PrintWriter("keys.cfg", "ASCII");
        writer.println(keys);
        writer.close();
      } catch (FileNotFoundException e) {
        e.printStackTrace();
      } catch (UnsupportedEncodingException e) {
        e.printStackTrace();
      }

      folder = "./" + keys + "/" + (String.valueOf(size)) + "/" + (String.valueOf(CommonState.r.getLastSeed()) + "/");
      File createFolder = new File(folder);
      createFolder.mkdirs();

      Node sender, target;

      if (ChordProtocol.random_targets > 0) {
        List<Node> targets = new ArrayList<>();

        for (int i = 0; i < ChordProtocol.random_targets; i++) {
          do {
            target = Network.get(CommonState.r.nextInt(size));
          } while (target == null || !target.isUp() || targets.contains(target));
          targets.add(target);
        }

        for (int i = 0; i < Network.size(); i++) {
          do {
            sender = Network.get(i);
          } while (sender == null || !sender.isUp());

          Node randomTarget = targets.get(CommonState.r.nextInt(targets.size()));
          LookUpMessage message = new LookUpMessage(sender, ((ChordProtocol) randomTarget.getProtocol(pid)).chordId, i);

          EDSimulator.add(10, message, sender, pid);
        }
      } else {
        do {
          // target = Network.get(CommonState.r.nextInt(size));
          target = Network.get(Configuration.getInt("random.seed") % Configuration.getInt("network.size"));
        } while (target == null || !target.isUp());

        System.out.println(target);
        System.out.println("Send to: " + ((ChordProtocol) target.getProtocol(pid)).chordId);

        for (int i = 0; i < Network.size(); i++) {
          do {
            sender = Network.get(i);
          } while (sender == null || !sender.isUp());

          LookUpMessage message = new LookUpMessage(sender, ((ChordProtocol) target.getProtocol(pid)).chordId, i);
          EDSimulator.add(10, message, sender, pid);

          final int bidirectionalKeys = ChordProtocol.bidirectionalKeys;

          if (bidirectionalKeys > 0) {
            Node targetP = target;
            Node targetS = target;

            for (int j = 0; j < bidirectionalKeys; j++) {
              int msgIdxP = size * (1 + j) + i;
              targetP = ((ChordProtocol) targetP.getProtocol(pid)).predecessor;
              LookUpMessage messageP = new LookUpMessage(sender,
                  ((ChordProtocol) targetP.getProtocol(pid)).chordId, msgIdxP);
              EDSimulator.add(10, messageP, sender, pid);

              int msgIdxS = size * (bidirectionalKeys + 1 + j) + i;
              targetS = ((ChordProtocol) targetS.getProtocol(pid)).successorList[0];
              LookUpMessage messageS = new LookUpMessage(sender,
                  ((ChordProtocol) targetS.getProtocol(pid)).chordId, msgIdxS);
              EDSimulator.add(10, messageS, sender, pid);
            }
          }

        }
      }

      return false;
    } else if (1 == executou) {
      // System.out.println(Arrays.toString(ChordProtocol.path));

      executou = 2;
      try {
        int size = ChordProtocol.path.length;
        String filename = folder + "output2.txt";
        FileWriter myWriter = new FileWriter(filename);

        int maxPathLength = 0;
        for (int i = 0; i < size; i++) {
          if (ChordProtocol.path[i] == null) {
            continue;
          }

          boolean containsValidNode = false;

          if (ChordProtocol.min_index > 0) {
            for (BigInteger peer : ChordProtocol.path[i]) {
              int nodeIndex = peer.intValue();
              if (nodeIndex >= ChordProtocol.min_index) {
                containsValidNode = true;
                break;
              }
            }
          } else {
            containsValidNode = true;
          }

          if (containsValidNode && maxPathLength < ChordProtocol.path[i].size()) {
            maxPathLength = ChordProtocol.path[i].size();
          }
        }

        // =============== PATH DISTRIBUTION ===================================
        Map<Integer, Integer> sizeDistribution = new TreeMap<>();
        int totalPaths = 0;

        for (int i = 0; i < size; i++) {
          if (ChordProtocol.path[i] == null)
            continue;

          boolean isValid = false;
          for (BigInteger peer : ChordProtocol.path[i]) {
            if (peer.intValue() >= ChordProtocol.min_index) {
              isValid = true;
              break;
            }
          }

          if (isValid) {
            int pathSize = ChordProtocol.path[i].size();
            sizeDistribution.put(pathSize, sizeDistribution.getOrDefault(pathSize, 0) + 1);
            totalPaths++;
          }
        }

        myWriter.write("Distribuição de Caminhos:\n");
        for (Map.Entry<Integer, Integer> entry : sizeDistribution.entrySet()) {
          myWriter.write(String.format("Tamanho %d - %d\n", entry.getKey(), entry.getValue()));
        }
        myWriter.write("\n");

        // =============== TREE EXPORTER =======================================
        // TreeExporter.exportReversePathTreesForAllNodes(maxPathLength, size, folder, null);
        // List<BigInteger> ids = Arrays.asList(
        //   BigInteger.valueOf(54678),
        //   BigInteger.valueOf(38860),
        //   BigInteger.valueOf(7728)
        // );
        // for (BigInteger id : ids) {
        //   TreeExporter.exportPathSizeComparison(
        //     id,
        //     Configuration.getInt("network.size"),
        //     size,
        //     folder
        //   );
        // }
        // TreeExporter.exportPathSizeComparison(
        //   BigInteger.valueOf(38860),
        //   Configuration.getInt("network.size"),
        //   size,
        //   folder
        // );
        // // =============== TREE EXPORTER =======================================

        // Selecionar tamanhos que somam X%
        List<Integer> selectedSizes = new ArrayList<>();
        int cumulativeCount = 0;
        double threshold = totalPaths * 1;

        List<Map.Entry<Integer, Integer>> sortedByFreq = new ArrayList<>(sizeDistribution.entrySet());
        sortedByFreq.sort((a, b) -> Integer.compare(b.getValue(), a.getValue()));

        for (Map.Entry<Integer, Integer> entry : sortedByFreq) {
          if (cumulativeCount >= threshold)
            break;
          selectedSizes.add(entry.getKey());
          cumulativeCount += entry.getValue();
        }

        myWriter.write("Tamanhos selecionados: " + selectedSizes + "\n");

        // Filtrar caminhos com esses tamanhos
        List<List<BigInteger>> selectedPaths = new ArrayList<>();
        for (int i = 0; i < size; i++) {
          if (ChordProtocol.path[i] != null && selectedSizes.contains(ChordProtocol.path[i].size())) {
            boolean isValid = false;
            for (BigInteger peer : ChordProtocol.path[i]) {
              if (peer.intValue() >= ChordProtocol.min_index) {
                isValid = true;
                break;
              }
            }

            if (isValid) {
              selectedPaths.add(ChordProtocol.path[i]);
            }
          }
        }

        // myWriter.write("Caminhos filtrados (80%+):\n");
        // for (List<BigInteger> path : selectedPaths) {
        // myWriter.write(path.toString() + "\n");
        // }
        // myWriter.write("\n");

        // =============== REVERSE PATH ========================================
        HashMap<BigInteger, Integer>[] reversePath = new HashMap[maxPathLength];

        for (int i = 0; i < maxPathLength; i++) {
          reversePath[i] = new HashMap<>();

          for (List<BigInteger> path : selectedPaths) {
            int currPeerIdx = path.size() - 1 - i;
            if (currPeerIdx >= 0) {
              BigInteger peer = path.get(currPeerIdx);
              reversePath[i].put(peer, reversePath[i].getOrDefault(peer, 0) + 1);
            }
          }
        }

        myWriter.write("\n");

        for (int i = 1; i < maxPathLength - 1; i++) {
          myWriter.write("HOP: " + i + "\n");

          for (HashMap.Entry<BigInteger, Integer> pair : reversePath[i].entrySet()) {
            myWriter.write(String.format("NODE %s %s\n", pair.getKey(), pair.getValue()));
          }

          myWriter.write("END_HOP " + i + "\n");
        }

        myWriter.write("The file was written until the end.\n");
        myWriter.close();
        System.out.println("Successfully wrote to the file 2.");
      } catch (IOException e) {
        System.out.println("An error occurred.");
        e.printStackTrace();
      }

      // removed self node from hop counting
      // file3
      // executou != 2 -> desligado
      // executou == 2 -> ligado
      if (executou == 2) {
        try {
          int size = ChordProtocol.path.length;
          String filename = folder + "output3.txt";
          FileWriter myWriter = new FileWriter(filename);

          int maxPathLength = 0;
          for (int i = 0; i < size; i++) {
            if (ChordProtocol.path[i] == null) {
              continue;
            }

            if (maxPathLength < ChordProtocol.path[i].size()) {
              maxPathLength = ChordProtocol.path[i].size();
            }
          }
          HashMap<BigInteger, Integer>[] reversePath = new HashMap[maxPathLength];
          for (int i = 0; i < maxPathLength; i++) {
            reversePath[i] = new HashMap<BigInteger, Integer>();

            int counter = 0;
            for (int j = 0; j < size; j++) {
              if (ChordProtocol.path[j] == null) {
                continue;
              }

              int currPeerIdx = ChordProtocol.path[j].size() - 1 - i;
              if (currPeerIdx >= 0) {
                counter++;
                BigInteger peer = ChordProtocol.path[j].get(currPeerIdx);
                if (reversePath[i].containsKey(peer)) {
                  int currTimes = reversePath[i].get(peer);
                  reversePath[i].replace(peer, currTimes + 1);
                } else {
                  reversePath[i].put(peer, 1);
                }
              }
            }
            int intermediateCounter = 0;
            for (Integer value : reversePath[i].values()) {
              if (value > 1) {
                intermediateCounter++;
              }
            }
            myWriter.write("hop " + i + ":\n\ttotal peers that pass through hop (excluding self): "
                + (counter - reversePath[i].size()) + "\n\t# of different peers in hop that are intermediate: "
                + intermediateCounter + "\n");
          }
          myWriter.write("\n");
          for (int i = 0; i < maxPathLength; i++) { // last hop only has leaf nodes
            // for (int i = 1; i < maxPathLength - 1; i++) { // last hop only has leaf nodes
            myWriter.write("HOP: " + i + "\n");
            // for(int j = 0; j < reversePath[i].size(); j++) {
            // myWriter.write(reversePath[i].get(j) + " " + +"\n");
            // }
            // https://stackabuse.com/java-how-to-get-keys-and-values-from-a-map
            for (HashMap.Entry<BigInteger, Integer> pair : reversePath[i].entrySet()) {
              myWriter.write(String.format("NODE %s %s\n", pair.getKey(), pair.getValue()));
              // myWriter.write(String.format("%s %s\n", pair.getKey(), pair.getValue() - 1));
            }
            myWriter.write("END_HOP " + i + "\n");
            myWriter.write("\n");
          }
          myWriter.write("The file was written until the end.\n");
          myWriter.close();
          System.out.println("Successfully wrote to the file 3.");

          // RedisManager.close();
        } catch (IOException e) {
          System.out.println("An error occurred.");
          e.printStackTrace();
        }
      }

      // raw statistics for python average
      // file6
      // executou != 2 -> desligado
      // executou == 2 -> ligado
      if (executou != 2) {
        try {
          boolean useNewOutput = true;

          int size = ChordProtocol.path.length;
          String filename = useNewOutput ? (folder + "new_output6.txt") : (folder + "output6.txt");
          FileWriter myWriter = new FileWriter(filename);

          int maxPathLength = 0;
          for (int i = 0; i < size; i++) {
            if (ChordProtocol.path[i] == null) {
              continue;
            }

            if (maxPathLength < ChordProtocol.path[i].size()) {
              maxPathLength = ChordProtocol.path[i].size();
            }
          }

          HashMap<BigInteger, Integer>[] reversePath = new HashMap[maxPathLength];
          for (int i = 0; i < maxPathLength; i++) {
            reversePath[i] = new HashMap<BigInteger, Integer>();

            int counter = 0;

            for (int j = 0; j < size; j++) {
              if (ChordProtocol.path[j] == null) {
                continue;
              }

              int currPeerIdx = ChordProtocol.path[j].size() - 1 - i;
              if (currPeerIdx >= 0) {
                counter++;
                BigInteger peer = ChordProtocol.path[j].get(currPeerIdx);
                if (reversePath[i].containsKey(peer)) {
                  int currTimes = reversePath[i].get(peer);
                  reversePath[i].replace(peer, currTimes + 1);
                } else {
                  reversePath[i].put(peer, 1);
                }
              }
            }
          }

          ArrayList<Integer>[] counts = (ArrayList<Integer>[]) new ArrayList[maxPathLength - 2];

          for (int i = 1; i < maxPathLength - 1; i++) { // first and last hops don't have useful data
            counts[i - 1] = new ArrayList<Integer>();

            for (Integer c : reversePath[i].values()) {
              counts[i - 1].add(c - 1);
            }

            Collections.sort(counts[i - 1], Collections.reverseOrder());

            int total = 0;
            for (int j = 0; j < counts[i - 1].size(); j++) {
              total += counts[i - 1].get(j);
            }

            // int sum = 0;
            // for (int j = 0; j < counts[i - 1].size(); j++) {
            // sum += counts[i - 1].get(j);
            // if (total * 0.8 <= sum) {
            // if (useNewOutput) {
            // myWriter.write(String.format("%s %d %d\n", "PAR", j + 1, counts[i -
            // 1].size()));
            // } else {
            // myWriter.write(String.format("%d %d\n", j + 1, counts[i - 1].size()));
            // }
            // break;
            // }
            // }
            // Seleciona entre os tipos de output
            if (useNewOutput) {
              newWriter(counts, myWriter, (i - 1), total);
            } else {
              oldWriter(counts, myWriter, (i - 1), total);
            }
          }
          myWriter.write("The file was written until the end.\n");
          myWriter.close();
          System.out.println("Successfully wrote to the file 6.");
        } catch (IOException e) {
          System.out.println("An error occurred.");
          e.printStackTrace();
        }
      }

      return false;
    }
    return false;
  }

  public ArrayList<Integer> fixedPercentages() {
    ArrayList<Integer> percentages = new ArrayList<>(Arrays.asList(1, 20, 40, 60, 80, 100));
    return percentages;
  }

  public ArrayList<Integer> dynamicPercentages(int start, int end, int step) {
    ArrayList<Integer> percentages = new ArrayList<>();

    if (start == 0) {
      start += step;
    }

    for (int i = start; i <= end; i += step) {
      percentages.add(i);
    }

    if (percentages.get(percentages.size() - 1) != end) {
      percentages.add(end);
    }

    return percentages;
  }

  public void newWriter(ArrayList<Integer>[] counts, FileWriter myWriter, int i, int total) throws IOException {
    // ArrayList<Integer> percentages = fixedPercentages();
    ArrayList<Integer> percentages = dynamicPercentages(5, 20, 4);

    myWriter.write(String.format("%s %d\n", "TOTAL", total));
    // System.out.println("SIZE: " + counts[i].size() + "\n" + "HOP: " + counts[i] +
    // "\n");

    for (int z = 0; z < percentages.size(); z++) {
      int finalIndex = (int) (Math.ceil(counts[i].size() * ((float) percentages.get(z) / 100)));

      int sum = 0;
      for (int p = 0; p < finalIndex; p++) {
        sum += counts[i].get(p);
      }

      myWriter.write(String.format("%s %d %d\n", "PER", percentages.get(z), sum));
    }

    myWriter.write("\n");
  }

  public void oldWriter(ArrayList<Integer>[] counts, FileWriter myWriter, int i, int total) throws IOException {
    int sum = 0;
    int j;
    for (j = 0; j < counts[i].size(); j++) {
      sum += counts[i].get(j);
      if (j == 0 || j == 4 || j == 9) {
        myWriter.write(String.format("%d %d\n", sum, total));
      }
    }
    if (j <= 4 || j <= 9) {
      myWriter.write(String.format("%d %d\n", total, total));
    }
    myWriter.write("\n");
  }

  public <T> List<T> intersection(List<T> list1, List<T> list2) {
    List<T> list = new ArrayList<T>();

    for (T t : list1) {
      if (list2.contains(t)) {
        list.add(t);
      }
    }

    return list;
  }
}
