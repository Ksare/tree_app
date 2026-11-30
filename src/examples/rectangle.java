package examples;

public class rectangle {
    double length;
    double height;

    public rectangle(double length, double height) {
        this.length = length;
        this.height = height;
    }

    void lh(double length, double height){

        this.length = length;
        this.height = height;

    }

    double squareRectangle(){
        return length * height;

    }
}
