package examples;

public class Worker {
    String name;
    String biseness;
    int money;

    Worker(String name, String biseness, int money){
        this.name = name;
        this.biseness = biseness;
        this.money = money;
    }

    String showInfo(){
        return "Name: " + name + " Biseness:  " + biseness + " Money: " + money;
    }
    void info(){
        System.out.print(showInfo());
    }


}
