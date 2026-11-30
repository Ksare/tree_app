package examples;

public class Smartphone {
    String brand;
    String model;
    int storageGb;
    double price;

    Smartphone(String brand,String model, int storageGb, double price)  {
        this.brand = brand;
        this.model = model;
        this.storageGb = storageGb;
        this.price = price;
    }
    Smartphone(String brand, String model, double price) {
        this(brand, model, 64, price);

    }
    Smartphone(String brand, String model){
        this(brand, model, 13400);
    }


    void displayInfo(){
        System.out.println("Бренд: " + brand + "\nМодель: " + model + "\nПамять: " + storageGb + "\nЦена: " + price);
    }



}
