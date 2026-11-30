package examples;

public class Rect {
    double width;
    double height;

    Rect(){
        this.width = 1;
        this.height = 1;
    }

    Rect(double size){
        this.width = size;
        this.height = size;
    }

    Rect(double width, double height){
        this.width = width;
        this.height = height;
    }

    double getArea(){
        return width * height;
    }

    void displayInfo(){
        System.out.println(getArea());
    }

}
