package examples;

public class Person {
   private String name;
   private int age;

    public Person(String name, int age) {
        this.name = name;
        this.age = age;

    }

    public String getName() {
        return name;
    }

    public int getAge() {
        return age;
    }



    Person(){
        this.name = "Неизвестно ";
        this.age = 0;
    }





    void displayInfo(){
        System.out.println("Name: " + name + "\nAge: " + age);
    }






}
