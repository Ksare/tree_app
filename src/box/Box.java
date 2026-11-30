package box;

public class Box {
    private double length;
    private double width;
    private double height;


    public Box(double length, double width, double height){
        this.length = length;
        this.width = width;
        this.height = height;
    }

    public Box(double size){
        this(size, size, size);

    }

    private double getVolume() {
        return length * width * height;

    }

    Box(Box another){
        this(another.length, another.width, another.height);
    }

    public Box increase(){
        return new Box(this.length * 2, this.width * 2, this.height * 2);
    }


   public int compare(Box another) {
        double currentBox = getVolume();
        double anotherBox = another.getVolume();
        int result;
        if (currentBox > anotherBox) {
            result = 1;
        } else if (currentBox < anotherBox) {
            result = -1;
        } else {
            result = 0;
        }
        return result;
    }

    public Box copy(){
        return new Box(this.length, this.width, this.height);

    }


    public void showVolume(){
        System.out.println(getVolume());

        }

    public void setDimens(double length, double width, double height){

        this.length = length;
        this.width = width;
        this.height = height;
    }
    }

