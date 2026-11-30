package test;

import box.Box;
import examples.MyMath;
import examples.Person;

public class Main {
    public static void main(String[] args) {
        String[] employes = getEmployess();

        String[] newEmloy = new String[employes.length + 1];
        for (int i = 0; i < employes.length; i++){
            newEmloy[i] = employes[i];
        }
        newEmloy[newEmloy.length - 1] = "James";
        employes = newEmloy;
        employes[0] = null;

        String[] newestEmploy = new String[employes.length - 1];{
            for (int i = 0, j = 0; i < employes.length; i++){
                String employ = employes[i];
                if(employ != null){
                    newestEmploy[j] = employ;
                    j++;
                }
            }
        }
        employes = newestEmploy;

        for (String employ : employes){
            System.out.println(employ);
        }




    }

  private static String[] getEmployess(){
        String[] employess = new String[3];
        employess[0] = "Ksare";
        employess[1] = "Clara";
        employess[2] = "Sara";
        return employess;
  }
}