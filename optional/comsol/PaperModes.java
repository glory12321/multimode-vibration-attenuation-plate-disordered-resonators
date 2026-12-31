import com.comsol.model.*;
import com.comsol.model.util.*;
import java.util.Locale;

/** Independent batch reconstruction of the archived 2x2 Solid Mechanics inputs.
 *  This diagnostic keeps the archived point-load sign for comparison only.
 *  The primary MATLAB FEM uses reciprocal spring reactions.
 */
public class PaperModes {
  public static void main(String[] args) { run(); }

  public static Model run() {
    Model m=ModelUtil.create("JovaBench");
    String[][] pars={
      {"a","1000[mm]"},{"b","1000[mm]"},{"h_plate","10[mm]"},
      {"rho_plate","2702[kg/m^3]"},{"m_P","rho_plate*a*b*h_plate"},
      {"omega_P1","8.5935*2*pi[Hz]"},{"mu","0.10"},{"mu_r1","0.8336"},
      {"m_r1","mu_r1*mu*m_P/4"},{"m_r2","(1-mu_r1)*mu*m_P/4"},
      {"k_r1","(1.0619*omega_P1)^2*m_r1"},{"k_r2","(0.8852*omega_P1)^2*m_r2"}
    };
    for (String[] pair:pars) m.param().set(pair[0],pair[1]);
    m.component().create("comp1",true);
    m.component("comp1").geom().create("geom1",3);
    GeomSequence geom=m.component("comp1").geom("geom1");
    geom.lengthUnit("mm");
    geom.geomRep("cadps");
    geom.create("blk1","Block");
    geom.feature("blk1").set("size",new String[]{"b","a","h_plate"});
    geom.create("pt6","Point");
    geom.feature("pt6").set("p",new String[]{"a/3","b/3","h_plate"});
    geom.create("arr1","Array");
    geom.feature("arr1").selection("input").set("pt6");
    geom.feature("arr1").set("size",new int[]{2,2,1});
    geom.feature("arr1").set("displ",new String[]{"a/3","b/3","0"});
    geom.run();
    m.component("comp1").material().create("mat1","Common");
    m.component("comp1").material("mat1").propertyGroup("def").set("density","2702[kg/m^3]");
    m.component("comp1").material("mat1").propertyGroup("def").set("youngsmodulus","70e9[Pa]");
    m.component("comp1").material("mat1").propertyGroup("def").set("poissonsratio","0.33");
    m.component("comp1").physics().create("solid","SolidMechanics","geom1");
    m.component("comp1").physics("solid").prop("ShapeProperty").set("order_displacement","2s");
    m.component("comp1").physics("solid").create("fix1","Fixed",2);
    m.component("comp1").physics("solid").feature("fix1").selection().set(1);
    m.component("comp1").mesh().create("mesh1");
    m.component("comp1").mesh("mesh1").create("ftet1","FreeTet");
    m.component("comp1").mesh("mesh1").feature("size").set("hauto",2);
    m.component("comp1").mesh("mesh1").run();
    m.study().create("std1");
    m.study("std1").create("eig","Eigenfrequency");
    m.study("std1").feature("eig").set("neigsactive",true);
    m.study("std1").feature("eig").set("neigs",30);
    m.study("std1").feature("eig").set("shiftactive",true);
    m.study("std1").feature("eig").set("shift","5[Hz]");
    m.study("std1").setGenPlots(false);
    m.study("std1").run();
    report(m,"BARE",5);
    m.component("comp1").variable().create("var1");
    m.component("comp1").variable("var1").set("omg","solid.omega");
    String[] names=new String[8], equations=new String[8];
    for (int j=1;j<=4;j++) {
      String av="aveop"+j, pl="pl"+j, u="U1"+j, v="U2"+j, w="W"+j;
      int node=4+j;
      m.component("comp1").cpl().create(av,"Average");
      m.component("comp1").cpl(av).selection().geom("geom1",0);
      m.component("comp1").cpl(av).selection().set(node);
      m.component("comp1").variable("var1").set(w,av+"(w)");
      // Archived convention. Both damping coefficients are zero.
      m.component("comp1").variable("var1").set("Fplate"+j,"-k_r1*("+u+"-"+w+")");
      m.component("comp1").physics("solid").create(pl,"PointLoad",0);
      m.component("comp1").physics("solid").feature(pl).selection().set(node);
      m.component("comp1").physics("solid").feature(pl).set("LoadType","TotalForce");
      m.component("comp1").physics("solid").feature(pl).set("Ftot",new String[]{"0","0","Fplate"+j});
      names[2*j-2]=u; names[2*j-1]=v;
      equations[2*j-2]="-m_r1*omg^2*"+u+"+k_r1*("+u+"-"+w+")+k_r2*("+u+"-"+v+")";
      equations[2*j-1]="-m_r2*omg^2*"+v+"+k_r2*("+v+"-"+u+")";
    }
    m.component("comp1").physics().create("ge","GlobalEquations","geom1");
    m.component("comp1").physics("ge").feature("ge1").set("name",names);
    m.component("comp1").physics("ge").feature("ge1").set("equation",equations);
    m.study("std1").run();
    report(m,"ARCHIVE_SIGN",13);
    // Matched control: same mesh, equations and tuning. Reverse only the
    // force applied to the plate to match -d[kr*(U-W)^2/2]/dW.
    for(int j=1;j<=4;j++) {
      m.component("comp1").variable("var1").set("Fplate"+j,"k_r1*(U1"+j+"-W"+j+")");
    }
    m.study("std1").run();
    report(m,"RECIPROCAL",13);
    return m;
  }
  private static void report(Model m,String label,int count) {
    String tag="out"+label;
    m.result().numerical().create(tag,"EvalGlobal");
    m.result().numerical(tag).set("expr",new String[]{"freq"});
    m.result().numerical(tag).set("unit",new String[]{"Hz"});
    double[] out=m.result().numerical(tag).getReal()[0];
    if(out.length<count) throw new IllegalStateException("Too few frequencies.");
    for(int i=0;i<count;i++)
      System.out.printf(Locale.ROOT,"JOVA,%s,%d,%.12g%n",label,i+1,out[i]);
  }
}
