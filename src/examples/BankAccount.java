package examples;

public class BankAccount {

    String accountNumber;
    double balance;

    BankAccount(String accountNumber, double initializeBalance){
        this.accountNumber = accountNumber;

        if (initializeBalance >= 0){
            this.balance = initializeBalance;
        }
        else {
            this.balance = 0.0;
        }
    }

    void deposit(double amount){
        if (amount > 0){
            balance += amount;
            System.out.println("Пополнение на " + amount + "рублей");
        }else System.out.println("Ошибка, вставьте купюры.");

    }

    void withdraw(double amount){
        if (amount > 0){
            if(amount <= balance){
                balance -= amount;
                System.out.println("Успешно снято: " + amount + " рублей");
                System.out.println("Ваш баланс: " + balance + " рублей");
            } else { System.out.println("Недостаточно средств");
        System.out.println("Запрошено: " + amount + "\nДоступно: " + balance);
        }}

    }

    void displayInfo(){
        System.out.println("Акаунт: " + this.accountNumber + "\nБаланс: " + this.balance);

    }

}
