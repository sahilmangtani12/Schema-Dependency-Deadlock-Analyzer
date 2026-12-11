import java.io.*;
import java.util.*;
import java.util.regex.*;

class Node { 
    String name;
    List<Edge> edges;
    int inDegree;

    Node(String name) {
        this.name = name;
        edges = new ArrayList<>();
        inDegree = 0;
    }

    void addEdge(Node toNode) {
        edges.add(new Edge(this, toNode));
    }
}

class Edge { 
    Node fromNode;
    Node toNode;

    Edge(Node fromNode, Node toNode) {
        this.fromNode = fromNode;
        this.toNode = toNode;
    }
}

public class SQLParser {
    public static class Queue {
        Node[] items;
        int front, rear;

        Queue(int size) {
            items = new Node[size];
            front = 0;
            rear = -1;
        }
    }

    public static List<String> tableNames = new ArrayList<>(); //list for storing tableNames
    public static List<Node> tableNodes = new ArrayList<>(); //list for storing nodes created from tableNames
    public static List<String> topologicalSortOrder = new ArrayList<>(); //list for storing dependency order


    public static Queue q;
    public static boolean isFull() {
        return q.rear == q.items.length - 1;
    }

    public static boolean isEmpty() {
        return q.front > q.rear;
    }

    public static void enqueue(Node zeroDegreeNode) {
        if (isFull()) {
            System.out.println("Queue is Full !");
            return;
        }
        q.items[++q.rear] = zeroDegreeNode;
    }

    public static Node dequeue() {
        if (isEmpty()) {
            System.out.println("Queue is Empty !");
            return null;
        }
        Node temp = q.items[q.front++];
        if (isEmpty()) {
            q.front = 0;
            q.rear = -1;
        }
        return temp;
    }

    public static void enququeZeroDegree() {
        for (Node node : tableNodes) {
            if (node.inDegree == 0) {
                enqueue(node);
                System.out.println("Enqueued: " + node.name);
            }
        }
    }

    public static void sortBasedOnDependency() {
        int nodeCount = 0;
        while (!isEmpty()) {
            Node currentNode = dequeue();
            topologicalSortOrder.add(currentNode.name);
            nodeCount++;

            for (Edge edge : currentNode.edges) {
                Node toNode = edge.toNode;
                toNode.inDegree--;

                if (toNode.inDegree == 0) {
                    enqueue(toNode);
                }
            }
        } 
        if (nodeCount < tableNodes.size()) {
            System.out.println("CYCLE DETECTED !");
            System.out.print("Tables in cyclic dependency are: ");
            for (Node node : tableNodes) {
                if (node.inDegree > 0) {
                    System.out.print(node.name + " ");
                }
            }
            System.out.println("\nUse Alter Statements to fix !");
        } else {
            System.out.println("Tables sorted in Dependency order with least dependency first are:");
            for (String name : topologicalSortOrder) {
                System.out.println(name);
            }
        }
    }

    public static void createTableNodes() {
        for (String name : tableNames) {
            tableNodes.add(new Node(name));
        }
        System.out.print("Created Nodes: ");
        for (Node nodes : tableNodes) {
            System.out.print(nodes.name + " ");
        }
        System.out.println();
    }

    public static Node getTableNode(String name) {
        for (Node node : tableNodes) {
            if (node.name.equals(name))
                return node;
        }
        return null;
    }

    public static void createForeignKeyEdges(String fileName) throws IOException {
        FileReader file = new FileReader(fileName);
        BufferedReader reader = new BufferedReader(file);
        String line;
        StringBuilder statement = new StringBuilder();

        while ((line = reader.readLine()) != null) {
            line = line.trim().toLowerCase();
            if (line.startsWith("#") || line.startsWith("--"))
                continue;
            statement.append(line).append(" ");
            if (line.endsWith(";")) {
                String query = statement.toString().trim();
                if (query.contains("foreign key")) {
                    String currentTable = query.split("\\s+")[2].replaceAll("[();'\"]", "");
                    Matcher m = Pattern.compile("foreign key\\s*\\([^)]*\\)\\s*references\\s+(\\w+)").matcher(query);
                    while (m.find()) { 
                        String toTable = m.group(1);
                        Node fromNode = getTableNode(currentTable);
                        Node toNode = getTableNode(toTable);
                        if (fromNode != null && toNode != null) {
                            fromNode.addEdge(toNode);
                            toNode.inDegree++;
                        } else {
                            System.out.println("Error: One or both nodes not found. From: " + currentTable + " To: " + toTable);
                        }
                    }
                }
                statement = new StringBuilder();
            }
        }
        reader.close();
    }

    public static void getTableNames(String fileName) throws IOException {
        FileReader file = new FileReader(fileName);
        BufferedReader reader = new BufferedReader(file);
        String line;
        StringBuilder statement = new StringBuilder();
        while ((line = reader.readLine()) != null) {
            line = line.trim().toLowerCase();
            if (line.startsWith("#") || line.startsWith("--"))
                continue;
            statement.append(line).append(" ");
            if (line.endsWith(";")) {
                String query = statement.toString().trim();
                if (query.startsWith("create table")) {
                    String[] splitQuery = query.split("\\s+");
                    String tableName = splitQuery[2].replaceAll("[();'\"]", "");
                    tableNames.add(tableName.trim());
                }
                statement = new StringBuilder();
            }
        }
        System.out.print("Tables in db are: ");
        for (String names : tableNames) {
            System.out.print(names + " ");
        }
        System.out.println();
        reader.close();
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        System.out.print("Enter fileName: ");
        String fileName = sc.next();
        try{
            getTableNames(fileName);
            createTableNodes();
            q = new Queue(tableNodes.size());
            createForeignKeyEdges(fileName);
            enququeZeroDegree();
            sortBasedOnDependency();
        }catch (FileNotFoundException e) {
            System.out.println("Error File not Found !");
            e.printStackTrace();
        } catch (IOException e) {
            System.out.println("Error Reading File !");
            e.printStackTrace();
        }
        sc.close();
    }
}
