package examples;

public class Students {
    String name;
    int age;

    public Students() {
        this.name = "Неизвестно";
        this.age = 18;
    }

    public Students(String name, int age) {
        this.name = name;
        this.age = age;
    }

    void displayInfo(){
        System.out.println("Name: " + name + "\nAge: " + age);
    }
}
