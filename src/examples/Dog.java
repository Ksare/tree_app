package examples;

import java.util.Scanner;

public class Dog {
    String name;
    int weight;
    String breed;
    int speed;

    String infoDog() {
        return name + ", " +  weight + " кг , " + breed;

    }

    void run(){
        Scanner scann = new Scanner(System.in);
        System.out.println("Введите скорость собаки: ");
        speed = scann.nextInt();
        for(int i = 0; i < speed; i++){
        System.out.print("Бегу ");}

    }
}
