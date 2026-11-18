/*********************************************
 * OPL 12.9.0.0 Model
 * Author: congong
 * Creation Date: 2024年10月26日 at 下午7:47:20
 *********************************************/

 int L = 1000000;
 float UT = ...; //单位运输成本
 int n = ...; 
 int nf = ...;
 int ns = ...;
 int nt = ...;
 int W = ...;
 
 int nv=4;
 range N1 = 1..nv; 
 range N2 = 1..nv+1; //表示调速区间的个数，永远是1..3
 range N3 = 0..nv+1;//表示调速区间的端点，永远是1..4
 
 range I0 = 0..n;
 range I = 1..n;
 range K = 1..ns;
 range J1 = 1..ns-1;
 range F = 1..nf;
 range T = 1..nt;
 range works = 1..W;

 int Mfj[F][K] = ...; //f工厂j阶段的机器集
 int MK = max(f in F, j in K)Mfj[f][j];
 range mK = 1..MK;
 
 float IHV[I] = ...; //健康值水平
 float DP[I][N3] = ...; //代表区间的分界点，可以把第一个元素改成d1
 // 定义集合
 {float} k = ...;
// 定义系数数组
 float ev[k] = ...; 
 
 int Pt[T][K] = ...; //t型工件j阶段加工时间
 int TP[I][T] = ...; //事先给定的0-1变量，判断i是否是t类型
 float UPT[K][F][mK] = ...; //某工厂某阶段某机器的单位时间加工成本
 float UIT[K][F][mK] = ...; //某工厂某阶段某机器的单位空闲时间成本
 int TE[F][I] = ...; //f工厂或仓库与客户i之间的运输时间
 float UH[T] = ...; //类型为t的备件的库存成本
 int N[F][T] = ...; //仓库f中t型备件的储存数量
 float UWC[I] = ...; //工件i的拖期权重成本
// int d1[I] = ...; //交付时间下限
// int d2[I] = ...; //交付时间上限
 float Tmin[I]=...;
 float Tmax[I]=...;
 int EE[I][I]=...;
 int Mt[works]=...;
 float LM[works]=...;
 int SE[I] = ...;
 
 dvar boolean S1[I][F]; //当工件i是在工厂f中加工的为1
 dvar boolean S2[I][F]; //当工件i由仓库f中供给时为1
 dvar boolean A[I][K][F][mK]; //如果工件i分配给f工厂的m阶段k机器取1，否则0
 dvar boolean B[I0][I0][K][F][mK]; //i在i1前，在fjk条件下i先于i1时取1（不需要立即）（且i < i1），i1先于i时取0，从I改为I0因为后面约束中有0
 dvar boolean X1[v in k][I]; // X1[v] 表示是否选择 v 对应的变量 X1
 dvar boolean Y[v in k][I]; // Y[v] 表示是否选择 v 对应的变量 Y
 dvar boolean Z[I][N2]; //第i个工件到达时间选用第n个区间时取1
 dvar boolean P[I][works];//表示任务j由工人w处理
 dvar boolean Q[I][works][I];//Q[i][w][j]=1 表示工人w处理任务i后接着处理j
 
 dvar int+ ST[I0][K]; //j阶段i工件的开始时间
 dvar int+ CT[I0][K]; //...的结束时间 
 dvar int+ PCT[K][F][mK]; //在jfk上的最大完工时间
 dvar int+ PST[K][F][mK]; //在jfk上的最小开始时间
 dvar int+ PIT[K][F][mK]; //在jfk上的空闲时间
 dvar int+ RT[I]; //工件的实际交付时间
 dvar int+ Rd1[I] ; 
 dvar int+ Rd2[I] ; 
// dvar int+ Cmax; //Cmax可以去掉

dvar int+ WST[works][I];//服务队w的工件j的开始时间
dvar int+ WCT[works][I];//服务队w的工件j的结束时间
 dvar float+ MST_linear[I][works]; // 表示 P[j][w] * WST[w][j]
 dvar float+ MET_linear[I][works]; // 表示 P[j][w] * WCT[w][j]
//dvar int+ MST[I];//工件j的维护开始时间;
//dvar int+ MET[I];//工件j的维护结束时间;
// dvar float+ RCO[I]; //实际产能产出
// dvar float+ ICO[I]; //理想产能产出
 dvar float+ Xt[I]; //交点横坐标
 dvar float+ Yt[I]; //交点纵坐标
 //用来处理非线性问题,
 dvar float+ K1[v in k][I]; //K1=X1[v]与Xt[I]相乘
 dvar float+ K2[v in k][I];
 dvar float+ Kt[v in k][I];
 dvar float+ K4[works][I];// max(RT - WCT, 0)
 dvar float+ K5[works][I];
 dvar float+ K6[works][I];
 dvar float+ K7[works][I];
 dvar float+ K8[works][I];

// 预计算常量CO
float CO[I][works];
execute {
  for (var i in I)
    for (var w in works)
      CO[i][w] = IHV[i] * LM[w] / 1.7485010206767055;
}
// dvar int sumZ[j in I] in 0..1;
 
 
 dexpr float tend = 2 * sum(i in I, t in T)(max(j in K)Pt[t][j] * TP[i][t])/nf; 
 dexpr float IC = sum(j in K, f in F, m in 1..Mfj[f][j])PIT[j][f][m] * UIT[j][f][m]; //总空闲时间成本
 dexpr float PC = sum(i in I, t in T, j in K, f in F, m in 1..Mfj[f][j])Pt[t][j] * TP[i][t] * A[i][j][f][m] * UPT[j][f][m]; //总加工成本
 dexpr float SC = sum(i in I, f in F, t in T)maxl(Rd1[i] - (CT[i][ns] + TE[f][i]), 0) * UH[t] * TP[i][t] + sum(f in F, t in T)(N[f][t] - sum(i in I)TP[i][t]*S2[i][f])*UH[t]*tend; //库存持有成本
 dexpr float TC = sum(i in I, f in F)S1[i][f] * TE[f][i] * UT + sum(i in I, f in F)S2[i][f] * TE[f][i] * UT; //运输成本
 dexpr float DC = sum(i in I)UWC[i]*maxl(RT[i] - Rd2[i], 0); //拖期成本
 dexpr float f1 = IC + PC + TC + SC +DC; 
 minimize f1;
 
//dexpr float ICO = sum (i in I) RT[i]*15.27; //理想是用最大的产能去算 
//dexpr float RCO1 = sum(i in I)(sum(v in k)(ev[v] * K1[v][i]) + sum(v in k)(ev[v] * (Kt[v][i] - K2[v][i])));
//dexpr float RCO2 = sum(i in I)sum( w in works) 0.89*(minl(maxl(K4[w][i],0),P[i][w]*IHV[i] * LM[w] / 1.7485010206767055)-maxl(P[i][w]*DP[i][nv]-K6[w][i],P[i][w]*(DP[i][nv]-Tmax[i])));
//dexpr float CL = ICO - RCO1- RCO2;
//minimize CL;	

 subject to
 {
  //任意工件只能且必须在一个确定的工厂加工或由一个仓库配送
  forall(i in I)
    cons01:
    sum(f in F) S1[i][f] + sum(f in F)S2[i][f] == 1;
  
  //保证从仓库配送的备件数量不能超过库存的持有
  forall(f in F, t in T)
    cons02:
    sum(i in I)S2[i][f] * TP[i][t] <= N[f][t];
  
  //一个工件的所有阶段都要在一个相同的工厂中完成，
  forall(i in I, j in K, f in F)
    cons03:
    sum(m in 1..Mfj[f][j])A[i][j][f][m] == S1[i][f];
  
  cons04://当i是加工所得时，结束时间=开始时间+加工时间
  forall(i in I, j in K)
    CT[i][j] == ST[i][j] + sum(t in T, f in F) Pt[t][j] * TP[i][t] * S1[i][f];
  
  cons05://任一阶段结束时间≤下一阶段开始时间
  forall(i in I, j in J1)
    CT[i][j] <= ST[i][j+1];
  
//  cons06://Cmax比最后一阶段的所有工件的加工时间要大
//  forall(i in I)
//    Cmax >= CT[i][ns];
  
  cons06://y等于1时说明i在i1前，此时若两个x等于1，则加工时间存在关系
  forall(i in I,i1 in I: i<i1, j in K, f in F, m in 1..Mfj[f][j])
    CT[i][j] <= ST[i1][j] + L*(3 - B[i][i1][j][f][m] - A[i][j][f][m] - A[i1][j][f][m]);
 
  cons07://y等于0的时候要反向
  forall(i in I,i1 in I: i<i1, j in K, f in F, m in 1..Mfj[f][j])
    CT[i1][j] <= ST[i][j] + L*(2 + B[i][i1][j][f][m] - A[i][j][f][m] - A[i1][j][f][m]);
 
  cons08://两个备件有先后关系时，这两个备件一定在同一个jfk上
  forall(i in I,i1 in I: i<i1, j in K, f in F, m in 1..Mfj[f][j])
    2 * B[i][i1][j][f][m] <= A[i][j][f][m] + A[i1][j][f][m];
  
  cons9://当i是机器上的第一个作业时，第0工件的结束时间 <= 第i个作业的开始时间
  forall(i in I, j in K)
    CT[0][j] <= ST[i][j] + L*(1 - sum(f in F, m in 1..Mfj[f][j])B[0][i][j][f][m]);
  
  cons10://i是第一个作业，且i1是jfk上的作业时，i1的开始时间一定大于i的结束时间
  forall(i in I,i1 in I: i!=i1, j in K, f in F, m in 1..Mfj[f][j])
    ST[i1][j] + L*(2 - B[0][i][j][f][m] - A[i1][j][f][m]) >= CT[i][j];
    
  cons11://保证一个机器上最多只有一个工件在初始位置加工
  forall(j in K, f in F, m in 1..Mfj[f][j])
    sum(i1 in I)B[0][i1][j][f][m] <= 1;
      
  cons12://如果jfk上没有第一个工件，则jfk上没有任何工件
  forall(i in I, f in F, j in K, m in 1..Mfj[f][j])
    sum(i1 in I)B[0][i1][j][f][m] >= A[i][j][f][m];
  
  cons13://i在jfk上 不代表一定是机器上的第一个工件
  forall(i in I, f in F, j in K, m in 1..Mfj[f][j])
    A[i][j][f][m] >= B[0][i][j][f][m];
    
  cons14://计算空闲时间
  forall(i in I, j in K, f in F, m in 1..Mfj[f][j])
    PCT[j][f][m] >= CT[i][j] - L * (1 - A[i][j][f][m]);
  
  cons15://计算空闲时间
  forall(i in I, j in K, f in F, m in 1..Mfj[f][j])
    PST[j][f][m] <= ST[i][j] + L * (1 - A[i][j][f][m]);
  
  cons16://计算空闲时间
  forall(j in K, f in F, m in 1..Mfj[f][j])
    PIT[j][f][m] == PCT[j][f][m] - PST[j][f][m] - sum(i in I, t in T)Pt[t][j] * TP[i][t] * A[i][j][f][m];
  
  cons17://保证仓库出来的货物的加工时间都是0
  forall(i in I)
    {
    sum(j in K)ST[i][j] <= L * (1-sum(f in F)S2[i][f]);
    sum(j in K)CT[i][j] <= L * (1-sum(f in F)S2[i][f]);
    }
    
  cons18://定义工件的实际到达时间
  forall(i in I, f in F){
//    RT[i] >= maxl(CT[i][ns] + TE[f][i], Rd1[i]);
    RT[i] >= CT[i][ns] + TE[f][i];
    RT[i]>=Rd1[i];}
  cons19://任意开始时间大于0
  forall(i in I, j in K)
    ST[i][j] >= 0;
    
  cons20://初始开始时间和结束时间为0
  forall(j in K)
    {
    ST[0][j] == 0;
    CT[0][j] == 0;
    }
  
 //运行
 
 //限制Z和Y还有X决策变量是二元决策变量
  
  cons21:
  forall(i in I) //选择斜率
      {
        sum(v in k) X1[v][i] == 1; // X1 必须选择一个元素
        sum(v in k) Y[v][i] == 1; // Y 必须选择一个元素
      }
  cons22:
  forall(i in I)
      sum(v in k)X1[v][i] * v >= sum(v in k)Y[v][i] * v; //保证先使用高转速

  cons23:
  forall(i in I) //每个工件只会出现在相邻两个位置之间
      {
        sum(n in N2)Z[i][n] == 1; 
        RT[i] >= sum(n in N2)DP[i][n-1] * Z[i][n];
        RT[i] <= sum(n in N2)DP[i][n] * Z[i][n];
      }
      
  cons24://计算
  //原式：Yt[i]-IHV[i]=v*Xt[i];Yt[i]=v*(Xt[i]-RT[i]) 
  //IBM ILOG CPLEX 的异常：CPLEX Error  5002: 'q1' is not convex.->。出现非线性约束
  
  forall(v in k, i in I,d in 2..nv)//线性化
      {
//    	在中间时
    	Yt[i] - IHV[i] >= v * Xt[i] - L * (1 - X1[v][i]) - L * (1 - Z[i][d]); //因为会出现s-2转s，所以Z为任意中间区间
    	Yt[i] - IHV[i] <= v * Xt[i] + L * (1 - X1[v][i]) + L * (1 - Z[i][d]);
    	Yt[i] >= v * (Xt[i] - RT[i]) - L * (1 - Y[v][i]) - L * (1 - Z[i][d]);
    	Yt[i] <= v * (Xt[i] - RT[i]) + L * (1 - Y[v][i]) + L * (1 - Z[i][d]);

    	//在两侧区域时选定转折点为y轴的交点
    	Xt[i] >= 0 - L*(1 - Z[i][1] - Z[i][nv+1]);
    	Xt[i] <= 0 + L*(1 - Z[i][1] - Z[i][nv+1]);
    	Yt[i] >= IHV[i] - L*(1 - Z[i][1] - Z[i][nv+1]);
    	Yt[i] <= IHV[i] + L*(1 - Z[i][1] - Z[i][nv+1]);
      }
  cons25:
  //落在左侧区间时,必定以最大速度运行
    forall(i in I)
      Y[5.264945237679111][i] >= Z[i][1];
  //当落在右侧区间时，必以最小速度运行
  cons26:
    forall(i in I)
      Y[1.7485010206767055][i] >= Z[i][nv+1];
      
 //维护
cons27:
// 每个任务最多被一个工人处理
  forall(j in I)
    sum(w in works) P[j][w] <= 1;
cons28:
forall(w in works) { // 规则1: 若succ[j][w][k]=1，则j和k都必须被分配给w，且j≠k
  forall(j in I, i in I: j != i) {
    // Q[j][w][k]隐含assign[j][w]=1
    Q[j][w][i] <= P[j][w];
    // Q[j][w][k]隐含assign[k][w]=1
    Q[j][w][i] <= P[i][w];
    // j和k都被分配给w时，才能有succ关系（反向约束）
    P[j][w] + P[i][w] - 1 >= Q[j][w][i] - L*(1 - Q[j][w][i]);
  }
}
forall(w in works) {   
  // 规则2: 每个任务最多有一个后继
  forall(j in I)
    sum(k in I: k != j) Q[j][w][k] <= 1;
}
forall(w in works) { 
  // 规则3: 每个工人有且仅有一个起始任务（无前驱）
  sum(j in I) (P[j][w] - sum(i in I: i != j) Q[i][w][j]) <= 1;
}

cons29:
//  // 工人任务开始时间必须在前驱结束后加上移动时间,原：
//  forall(w in works, j in I, k in I)
//  (Q[j][w][k]==1) => (WST[w][k] >= WCT[w][j] + EE[j][k]);
  
  forall(w in works, j in I, k in I:j!=k){
    WST[w][k] >= WCT[w][j] + EE[j][k]-L*(1-Q[j][w][k]);
}  
//cons30://原
//// 维护开始时间必须晚于工人到达时间SE[j]
//  forall(w in works, j in I)
//    P[j][w]==1 => (WST[w][j] >= SE[j]);
//
//cons31:
//// 维护结束时间计算
//  forall(w in works, j in I)
//    P[j][w]==1 => (WCT[w][j] == WST[w][j] + Mt[w]);

cons30://线性化
forall(w in works, j in I)
  WST[w][j] >= SE[j] - L*(1 - P[j][w]);

cons31:
//forall(w in works, j in I) {
//  WCT[w][j] >= WST[w][j] + Mt[w] - L*(1 - P[j][w]);
//  WCT[w][j] <= WST[w][j] + Mt[w] + L*(1 - P[j][w]);
//}
forall(w in works, j in I) {
  WCT[w][j] == WST[w][j] + Mt[w]* P[j][w];
}
cons32:
//MST_linear与assign、WST的关系
//forall(j in I, w in works) {
//  MST_linear[j][w] <= L * P[j][w];          // 当Z=0时强制为0
//  MST_linear[j][w] <= WST[w][j];                // 上限不超过WST
//  MST_linear[j][w] >= WST[w][j] - L*(1 - P[j][w]); // 当Z=1时等于WST
////  MST_linear[j][w] >= 0;
//}
//
//// --- 维护时间窗约束 ---
//  forall(j in I) {
//    // 维护开始时间必须在[Tmin[j], Tmax[j]]之间（若被处理）
//    sum(w in works) MST_linear[j][w] >= Tmin[j];//太严格会松驰，1，需要定义好数据，2，或者规定0到Tmax
//    sum(w in works) MST_linear[j][w] <= Tmax[j];
//  }
// --- 1. 强制未分配任务的WST归零 ---
forall(j in I, w in works) {
  WST[w][j] <= L * P[j][w];
  WST[w][j] >= 0;
}

// --- 2. 维护时间窗约束 ---
forall(j in I) {
  sum(w in works) WST[w][j] >= Tmin[j];
  sum(w in works) WST[w][j] <= Tmax[j];
}


cons33:
//forall(j in I) {//原
//    // 若未被维护：Rd1/Rd2取自原区间
//    (sum(w in works) P[j][w] == 0) => Rd1[j] == sum(n in N1) Z[j][n] * DP[j][n];
//     (sum(w in works) P[j][w] == 0) => Rd2[j] == sum(n in N1) Z[j][n] * DP[j][n+1];
//
//	// 若被维护：Rd1固定为DP[j][3], Rd2考虑维护完成时间
//    (sum(w in works) P[j][w] == 1) => Rd1[j] == DP[j][3];
//    (sum(w in works) P[j][w] == 1) => (Rd2[j] >= d2[j] + sum(w in works) (IHV[j] * LM[w] / 0.5 * P[j][w] + WCT[j][w]));;
//
//  }

//forall(j in I)
//    sumZ[j] == sum(w in works) P[j][w];
// --- 未维护情况约束 ---
forall(j in I) {
  // Rd1[j]取自区间下限
  Rd1[j] >= sum(n in N1) Z[j][n] * DP[j][n-1] - L * (sum(w in works) P[j][w]);
  Rd1[j] <= sum(n in N1) Z[j][n] * DP[j][n-1] + L * (sum(w in works) P[j][w]);
 // Rd2[j]取自区间上限(不对，因为调速会使得)
  Rd2[j] >= sum(n in N1) Z[j][n] * DP[j][n] - L * (sum(w in works) P[j][w]);
  Rd2[j] <= sum(n in N1) Z[j][n] * DP[j][n] + L * (sum(w in works) P[j][w]);
}

// --- 维护情况约束 ---
// 线性化 MET_linear = P * WCT
//forall(j in I, w in works) {
//  MET_linear[j][w] <= L * P[j][w];          // 当assign=0时强制为0
//  MET_linear[j][w] <= WCT[w][j];                // 上限不超过WET
//  MET_linear[j][w] >= WCT[w][j] - L*(1 - P[j][w]); // 当assign=1时等于WET
////  MET_linear[j][w] >= 0;
//}  
// --- 1. 强制未分配任务的WCT归零 ---
forall(j in I, w in works) {
  WCT[w][j] <= L * P[j][w];  // 当P=0时，WCT=0
  WCT[w][j] >= 0;
}
forall(j in I) {
  // Rd1[j]固定
  Rd1[j] >= DP[j][nv] - L * (1 - (sum(w in works) P[j][w]));
  Rd1[j] <= DP[j][nv] + L * (1 - (sum(w in works) P[j][w]));}
  
  // Rd2[j]考虑维护完成时间
  forall(j in I) {
//  forall(w in works) {
    Rd2[j] <= DP[j][nv] + sum(w in works)(IHV[j] * LM[w] / 1.7485010206767055 * P[j][w] + WCT[w][j]);
//    +MET_linear[j][w]; 

//  }
}
 
////需求场点维护开始时间与维护结束时间的关系
//cons34:
//// 维护开始时间与MST关联
//  forall(j in I)
//    MST[j] == sum(w in works) MST_linear[j][w];

////理想交货时间的计算
//cons35:
//
//forall(j in I)
//    MET[j] == sum(w in works) MET_linear[j][w];
    

cons34:

// 添加线性化约束
  //线性化1 令K1 == X1 * Xt
  forall(v in k, i in I)
      {
        K1[v][i] <= L * X1[v][i];
        K1[v][i] <= Xt[i];
        K1[v][i] >= Xt[i] - L * (1 - X1[v][i]);
//        K1[v][i] >= 0;
      }
      
        //令Kt == Rt * Xt
  forall(v in k, i in I)
      {
        Kt[v][i] <= L * Y[v][i];
        Kt[v][i] <= RT[i];
        Kt[v][i] >= RT[i] - L * (1 - Y[v][i]);
//        Kt[v][i] >= 0;
      }
      
  //令K2 == Y * Xt
  forall(v in k, i in I)
      {
        K2[v][i] <= L * Y[v][i];
        K2[v][i] <= Xt[i];
        K2[v][i] >= Xt[i] - L * (1 - Y[v][i]);
//        K2[v][i] >= 0;
      }

//K4 = RT*P
forall(i in I,w in works) {
    K4[w][i] <=L * P[i][w];  
    K4[w][i] <= RT[i];
    K4[w][i] >= RT[i] - L * (1 - P[i][w]);
  }

//K5 =
forall(i in I,w in works) {
    K5[w][i] <=L * P[i][w];  
    K5[w][i] <= WCT[w][i];
    K5[w][i] >= WCT[w][i] - L * (1 - P[i][w]);
  }

//K6 =
forall(i in I,w in works) {
    K6[w][i] <=L * P[i][w];  
    K6[w][i] <= WST[w][i];
    K6[w][i] >= WST[w][i] - L * (1 - P[i][w]);
  }
} 

//execute {
//    // ===== CL 相关变量 =====
//  var ICO = 0;
//  for (var i in I)
//    ICO += RT[i] * 15.27;
//
//  var RCO1 = 0;
//  for (var i in I) {
//    for (var v in k)
//      RCO1 += ev[v] * K1[v][i];
//    for (var v in k)
//      RCO1 += ev[v] * (Kt[v][i] - K2[v][i]);
//  }
//
//  var RCO2 = 0;
//  for (var i in I)
//    for (var w in works) {
//      var part1 = K4[w][i];
//      if (part1 < 0) part1 = 0;
//      var limit = P[i][w] * IHV[i] * LM[w] / 1.7485010206767055;
//      if (part1 > limit) part1 = limit;
//
//      var part2a = P[i][w] * DP[i][nv] - K6[w][i];
//      var part2b = P[i][w] * (DP[i][nv] - Tmax[i]);
//      if (part2a < part2b) part2a = part2b;  // max
//
//      RCO2 += 0.89 * (part1 - part2a);
//    }
//
//  var CL_val = ICO - RCO1 - RCO2;
//  writeln("CL = ", CL_val);
//}
execute {
  // ===== f1 相关变量 =====
  var IC = 0;
  var PC = 0;
  var SC = 0;
  var TC = 0;
  var DC = 0;

  // IC
  for (var j in K)
    for (var f in F)
      for (var m = 1; m <= Mfj[f][j]; m++)
        IC += PIT[j][f][m] * UIT[j][f][m];

  // PC
  for (var i in I)
    for (var t in T)
      for (var j in K)
        for (var f in F)
          for (var m = 1; m <= Mfj[f][j]; m++)
            PC += Pt[t][j] * TP[i][t] * A[i][j][f][m] * UPT[j][f][m];

  // tend
  var tend = 0;
  for (var i in I)
    for (var t in T) {
      var maxPt = -1e9;
      for (var j in K)
        if (Pt[t][j] > maxPt) maxPt = Pt[t][j];
      tend += maxPt * TP[i][t];
    }
  tend = 2 * tend / nf;

  // SC
  for (var i in I)
    for (var f in F)
      for (var t in T) {
        var val1 = Rd1[i] - (CT[i][ns] + TE[f][i]);
        if (val1 < 0) val1 = 0;
        SC += val1 * UH[t] * TP[i][t];
      }
  for (var f in F)
    for (var t in T) {
      var sumTP = 0;
      for (var i in I) sumTP += TP[i][t] * S2[i][f];
      SC += (N[f][t] - sumTP) * UH[t] * tend;
    }

  // TC
  for (var i in I)
    for (var f in F)
      TC += S1[i][f] * TE[f][i] * UT;
  for (var i in I)
    for (var f in F)
      TC += S2[i][f] * TE[f][i] * UT;

  // DC
  for (var i in I) {
    var delay = RT[i] - Rd2[i];
    if (delay < 0) delay = 0;
    DC += UWC[i] * delay;
  }

  var f1_val = IC + PC + TC + SC + DC;


  // ===== CL 相关变量 =====
  var ICO = 0;
  for (var i in I)
    ICO += RT[i] * 15.27;

  var RCO1 = 0;
  for (var i in I) {
    for (var v in k)
      RCO1 += ev[v] * K1[v][i];
    for (var v in k)
      RCO1 += ev[v] * (Kt[v][i] - K2[v][i]);
  }

  var RCO2 = 0;
  for (var i in I)
    for (var w in works) {
      var part1 = K4[w][i];
      if (part1 < 0) part1 = 0;
      var limit = P[i][w] * IHV[i] * LM[w] / 1.7485010206767055;
      if (part1 > limit) part1 = limit;

      var part2a = P[i][w] * DP[i][nv] - K6[w][i];
      var part2b = P[i][w] * (DP[i][nv] - Tmax[i]);
      if (part2a < part2b) part2a = part2b;  // max

      RCO2 += 0.89 * (part1 - part2a);
    }

  var CL_val = ICO - RCO1 - RCO2;


  // ===== 输出 =====
  writeln("f1 = ", f1_val);
  writeln("CL = ", CL_val);
}


