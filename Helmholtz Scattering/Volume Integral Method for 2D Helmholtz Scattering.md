# 用体积分方法求解二维 Helmholtz 正散射问题

考虑一束已知平面波照射两个穿透性散射体的二维散射问题，目标是求得物体内部的复波场、两者之间反复散射产生的波以及向外传播的散射场。波场遍布整个平面，但产生散射的材料反差集中于有限区域；体积分法先求出该有界区域上的总场，再由此计算全空间中的散射场。

## 一、问题建模：从散射方程到线性系统

### 1.1 场分离与 Lippmann–Schwinger 积分方程

考虑二维、等密度、无损介质，取时间因子 $e^{-i\omega t}$。背景折射率归一化为 $1$，背景波数为 $k>0$。已知折射率 $n(x)>0$，材料反差 $\chi(x)=n^2(x)-1$ 的支撑 $D$ 有界。对单位方向向量 $d$，入射平面波满足

$$
u^{\rm inc}(x)=e^{ikd\cdot x},\qquad
\Delta u^{\rm inc}=-k^2|d|^2 u^{\rm inc}=-k^2 u^{\rm inc}.
$$

总场 $u=u^{\rm inc}+u^{\rm s}$ 满足 $(\Delta+k^2n^2)u=0$，散射场 $u^{\rm s}$ 满足关于方向一致的二维 Sommerfeld 外向辐射条件：

$$
\lim_{r\to\infty}\sqrt r\,(\partial_r u^{\rm s}-ik u^{\rm s})=0.
$$

为避免代入时漏掉 $n^2$ 所乘的场，先保留原介质算子，将场分离代入总场方程得

$$
\begin{aligned}
(-\Delta-k^2 n^2)u^{\rm s}
&=-(-\Delta-k^2 n^2)u^{\rm inc}\\
&=(\Delta+k^2 n^2)u^{\rm inc}
=k^2(n^2-1)u^{\rm inc}=k^2\chi u^{\rm inc}.
\end{aligned}
$$

将左端按 $n^2=1+\chi$ 展开，并把 $-k^2\chi u^{\rm s}$ 移至右端：

$$
(-\Delta-k^2)u^{\rm s}
=k^2\chi u^{\rm inc}+k^2\chi u^{\rm s}
=k^2\chi u.
$$

记 $L_0=-\Delta-k^2$，称 $q=k^2\chi u$ 为**等效体源**；它仅在 $D$ 内非零，强度由当地总场决定。设 $G_k$ 为 $L_0$ 的外向基本解，即 $L_0G_k=\delta_0$。平移点源后 $L_{0,x}G_k(x-y)=\delta(x-y)$，于是

$$
L_{0,x}\int_DG_k(x-y)q(y)\,dy
=\int_D\delta(x-y)q(y)\,dy=q(x).
$$

该体势同时满足散射场的源方程和外向条件，由外向解的唯一性知其即为 $u^{\rm s}$。代回 $u=u^{\rm inc}+u^{\rm s}$，得到 Lippmann–Schwinger 方程：

$$
\boxed{u(x)-k^2\int_DG_k(x-y)\chi(y)u(y)\,dy=u^{\rm inc}(x).}
\tag{1}
$$

在双体情形下，第一个物体处的 $u(y)$ 已包含第二个物体送来的波，反之亦然，联立求解式（1）便把两个物体之间的多次散射包含进来。

### 1.2 第二类积分方程与 GMRES 求解

记 $(D_\chi v)(y)=\chi(y)v(y)$ 与传播算子 $(Kf)(x)=\int_DG_k(x-y)f(y)\,dy$。将目标点限制在 $D$，相应算子记为 $K_{DD}$，令 $t=u|_D$、$b=u^{\rm inc}|_D$，式（1）化为含恒等项的第二类积分方程

$$
At=b,\qquad A=I-k^2K_{DD}D_\chi.
\tag{2}
$$

对试探场 $v$ 依次计算 $\chi v$、体势 $K_{DD}(\chi v)$ 及 $v-k^2K_{DD}(\chi v)$，即完成一次 $v\mapsto Av$。残差 $b-Av=b+k^2K_{DD}(\chi v)-v$ 具有直接的物理含义：它衡量入射场加上试探场诱导的散射后，与试探场本身相差多少。GMRES 在离散网格上寻找使这个差足够小的解。

求得 $t$ 后，对任意目标点均有

$$
u^{\rm s}(x)=k^2\int_DG_k(x-y)\chi(y)t(y)\,dy,\qquad
u(x)=u^{\rm inc}(x)+u^{\rm s}(x).
\tag{3}
$$

要实现这两步，还需确定单位点源的基本解，以及源点和目标点重合时的积分计算。

## 二、积分方程的具体计算

### 2.1 从 Bessel 方程推导二维外向 Green 函数

将单位点源放在原点。均匀背景具有旋转对称性，故 $G_k(x)=g(r)$，其中 $r=|x|$。在 $r>0$ 处点源消失，径向 Laplace 算子给出

$$
g''(r)+\frac1r g'(r)+k^2g(r)=0.
$$

作变换 $z=kr$、$g(r)=v(z)$，则 $g'=kv'$、$g''=k^2v''$，代回并乘以 $r^2$ 得零阶 Bessel 方程：

$$
z^2v''+zv'+z^2v=0.
$$

其两个线性无关解为 $J_0(z)$、$Y_0(z)$；改用组合 $H_0^{(1)}=J_0+iY_0$、$H_0^{(2)}=J_0-iY_0$，通解仍为两者的线性组合。对大的正实数 $z$，有渐近式（[NIST DLMF，大参数渐近式](https://dlmf.nist.gov/10.17)）

$$
H_0^{(1)}(z)\sim\sqrt{\frac{2}{\pi z}}e^{i(z-\pi/4)},\qquad
H_0^{(2)}(z)\sim\sqrt{\frac{2}{\pi z}}e^{-i(z-\pi/4)}.
$$

乘回 $e^{-i\omega t}$，第一项的等相位面 $kr-\omega t=\text{常数}$ 向增大的 $r$ 移动，第二项向减小的 $r$ 移动。外向辐射条件选取第一项，故 $g(r)=C H_0^{(1)}(kr)$，常数 $C$ 由单位点源的强度决定。

在半径 $\epsilon$ 的小圆盘上积分 $(-\Delta-k^2)G_k=\delta_0$，由散度定理得

$$
-2\pi\epsilon\,g'(\epsilon)-k^2\int_{|x|<\epsilon}g(|x|)\,dx=1.
$$

当 $z\to0$ 时，$J_0(z)=1+O(z^2)$，$Y_0(z)=\frac{2}{\pi}(\log(z/2)+\gamma)+O(z^2|\log z|)$，其中 $\gamma$ 为 Euler 常数。因此 $\epsilon g'(\epsilon)\to 2iC/\pi$，圆盘内第二项为 $O(\epsilon^2|\log\epsilon|)$。取极限得 $-4iC=1$，即 $C=i/4$。平移回任意源点 $y$，得到

$$
\boxed{G_k(x-y)=\frac{i}{4}H_0^{(1)}(k|x-y|).}
\tag{4}
$$

由式（4）立即得到后续所需的三个性质：核仅依赖相对位移，故体势为卷积；远场按 $r^{-1/2}$ 衰减并携带外向相位；固定 $k$ 时在原点附近有展开（[NIST DLMF，Bessel 函数的幂级数](https://dlmf.nist.gov/10.8)）

$$
G_k(r)=-\frac{1}{2\pi}\left(\log\frac{kr}{2}+\gamma\right)
+\frac i4+O\!\left((kr)^2|\log(kr)|\right).
\tag{5}
$$

式（5）刻画了对数弱奇性，其符号还可用小圆通量 $-2\pi rG_k'(r)\to1$ 核对。

### 2.2 弱奇异积分与截断核的 Fourier 变换

对有界密度，在目标点周围取极坐标，当 $0<\epsilon<1$ 时有

$$
\int_{|z|<\epsilon}|\log|z||\,dz
=2\pi\int_0^\epsilon(-\log r)\,r\,dr
=\pi\epsilon^2\left(-\log\epsilon+\tfrac12\right).
$$

因此原积分按通常意义存在。问题出在网格离散上：朴素求和 $h^2\sum_jG_k(x_i-x_j)f_j$ 的对角项需要 $G_k(0)$，简单删掉这一项则会丢掉该节点附近有限的自作用贡献。Vico–Greengard–Ferrando（VGF）方法在频域生成整套积分权重，同时处理对角项与近邻项（[VGF 原论文](https://arxiv.org/abs/1604.03155)）。

取包含所需源点和目标点的计算方形 $\Omega=[-L/2,L/2)^2$，选定 $\sqrt2L<R<2L$，构造截断核

$$
G_{k,R}(z)=G_k(z)\mathbf 1_{|z|<R}.
$$

方形直径为 $\sqrt2L$，实际源–目标点对的距离都小于 $R$，故对支撑于方形内的密度，$(G_{k,R}*f)(x)=(G_k*f)(x)$ 在方形内精确成立；上界 $R<2L$ 使截断圆盘能放进边长 $4L$ 的中心预计算盒，且截去远处核值后原点的对数奇性仍完整保留。

采用如下 Fourier 变换约定：

$$
\widehat g(\xi)=\int_{\mathbb R^2}g(z)e^{-i\xi\cdot z}\,dz,\qquad
g(z)=\frac{1}{(2\pi)^2}\int_{\mathbb R^2}\widehat g(\xi)e^{i\xi\cdot z}\,d\xi .
$$

令 $\rho=|\xi|$，将极角起点对准 $\xi$，利用角向积分 $\int_0^{2\pi}e^{-i\rho r\cos\theta}\,d\theta=2\pi J_0(\rho r)$ 可得

$$
\widehat G_{k,R}(\rho)=\frac{i\pi}{2}\int_0^R r H_0^{(1)}(kr)J_0(\rho r)\,dr.
\tag{6}
$$

该径向积分可解析求出。记 $H(r)=H_0^{(1)}(kr)$、$J(r)=J_0(\rho r)$，两者分别满足 $(rH')'=-k^2rH$ 与 $(rJ')'=-\rho^2rJ$。第一式乘以 $J$ 减去第二式乘以 $H$，得

$$
\frac{d}{dr}\{r(JH'-HJ')\}=(\rho^2-k^2)rJH.
$$

在 $0$ 到 $R$ 上积分。原点处 $J\to1$、$rH'\to 2i/\pi$、$rHJ'\to0$；在 $R$ 处利用 $J_0'=-J_1$ 和一阶 Hankel 导数关系 $(H_0^{(1)})'=-H_1^{(1)}$。令 $a=kR,\ b=\rho R$ 并简写 $H_\nu=H_\nu^{(1)}$，得到

$$
(\rho^2-k^2)\int_0^R rJH\,dr
=bJ_1(b)H_0(a)-aJ_0(b)H_1(a)-\frac{2i}{\pi}.
$$

乘回式（6）的系数 $i\pi/2$，即得截断核的 Fourier 符号：

$$
\boxed{\widehat G_{k,R}(\rho)=
\frac{1+\frac{i\pi}{2}\left[bJ_1(b)H_0(a)-aJ_0(b)H_1(a)\right]}
{\rho^2-k^2}}\qquad(\rho\ne k).
\tag{7}
$$

分子里的常数 $1$ 来自原点通量。在频率 $\rho=k$ 处，式（6）有限而式（7）的分子分母同时为零。设分子为 $F(b)$，利用 $(bJ_1(b))'=bJ_0(b)$ 可算得极限值

$$
\begin{aligned}
F'(b)&=\frac{i\pi}{2}\left[bJ_0(b)H_0(a)+aJ_1(b)H_1(a)\right],\\
\widehat G_{k,R}(k)&=\lim_{b\to a}R^2\frac{F(b)}{b^2-a^2}
=\frac{R^2F'(a)}{2a}
=\frac{i\pi R^2}{4}\left[J_0(a)H_0(a)+J_1(a)H_1(a)\right].
\end{aligned}
$$

实际计算中，在 $\rho$ 接近 $k$ 处直接相减也会损失精度。令 $\delta=(\rho-k)R$，将 $F(a+\delta)$ 按 $\delta$ 展开并用 $F(a)=0$ 约掉分子分母的公共因子 $\delta$。本实现在 $|\delta|\le 0.01$ 时使用

$$
\widehat G_{k,R}(\rho)\approx
\frac{R^2}{2a+\delta}
\sum_{j=1}^{7}\frac{F^{(j)}(a)}{j!}\delta^{j-1}.
$$

其余频率按式（7）求值，分母按 $(\rho-k)(\rho+k)$ 计算。至此，空间中的对数奇点通过径向积分进入 Fourier 符号，频域闭式中的可去奇点也由上述展开稳定求值。

### 2.3 从 Fourier 符号生成 Nyström 权重与 FFT 卷积

每轴取 $N$ 个等距节点（$N$ 为偶数），步长 $h=L/N$。以二维整数下标 $i,j$ 标记节点，则 $x_i-x_j=h(i-j)$。预计算取每轴 $M=4N$ 个点，保持物理步长 $h$，频率步长为 $\Delta\xi=2\pi/(Mh)$，频率网格点记为 $\xi_\ell=\ell\Delta\xi$，其中 $\ell\in\{-M/2,\ldots,M/2-1\}^2$。

由卷积定理，$(Kf)(x_i)$ 是 $\widehat G_{k,R}\widehat f$ 的 Fourier 反演。在有限频率网格上求积，并用密度的网格样本近似 $\widehat f$，有

$$
\begin{aligned}
(Kf)(x_i)
&\approx \frac{(\Delta\xi)^2}{(2\pi)^2}
\sum_\ell \widehat G_{k,R}(|\xi_\ell|)e^{i\xi_\ell\cdot x_i}
\left(h^2\sum_j f_j e^{-i\xi_\ell\cdot x_j}\right)\\
&=\sum_j f_j\,\frac1{M^2}\sum_\ell \widehat G_{k,R}(|\xi_\ell|)
                   e^{2\pi i\ell\cdot(i-j)/M}.
\end{aligned}
$$

第二行交换了有限求和次序，并用了 $(\Delta\xi)^2h^2/(2\pi)^2=M^{-2}$。以相对位移 $p=i-j$ 命名内层求和，便得到 Nyström 离散

$$
w_p=\frac{1}{M^2}\sum_\ell\widehat G_{k,R}(|\xi_\ell|)
e^{2\pi i\ell\cdot p/M},\qquad
(K_h f)_i=\sum_jw_{i-j}f_j.
\tag{8}
$$

其中同一点对自身的贡献为 $w_0 f_i$，$w_0=M^{-2}\sum_\ell\widehat G_{k,R}(|\xi_\ell|)$，对角项和近邻项由同一次二维逆 FFT 生成。例如取 $k=80,L=2.5,N=256,R=3.75$，可得 $w_0\approx 2.23969\times10^{-5}+2.38423\times10^{-5}i$。该权重已含面积因子 $h^2$，由整套频域求积确定，将它当成常密度小方格上核积分的精确值会混淆两种离散。固定 $k$ 时，若源密度零延拓后属于 $C_c^\infty(\mathbb R^2)$，VGF 体势求积误差随网格加密比任意固定代数阶更快地衰减；实际介质的有限光滑性与短波分辨率均会影响精度。

每次迭代无需在 $4N\times4N$ 网格上作变换。$N$ 个物理节点只用到 $-(N-1),\ldots,N-1$ 的位移，故沿每轴从 $4N$ 权重表取 $0,\ldots,N-1,-N,\ldots,-1$ 组成 $2N\times2N$ 的数组 $W$，并预存 $\Lambda=\mathrm{FFT}_2(W)$。将密度放入同尺寸零数组的前 $N\times N$ 块记为 $E_N f$，以 $\mathcal R_N$ 取回相同位置的块，式（8）可写为

$$
K_h f=\mathcal R_N\,\mathrm{IFFT}_2
\left(\Lambda\odot\mathrm{FFT}_2(E_N f)\right).
\tag{9}
$$

这里 $\odot$ 表示逐点乘。以一维三节点为例，首点势为 $w_0 f_0+w_{-1}f_1+w_{-2}f_2$：长度为 3 的循环卷积会把 $-2$ 与 $+1$ 当成同一位移；补至长度 6 后两者分别存于下标 4 和 1，在保留的三个输出中恰好给出非周期求和。二维沿两个坐标方向作同样嵌入，单次卷积的计算量由直接求和的 $O(N^4)$ 降至 $O(N^2\log N)$（$N$ 指每轴点数）。

### 2.4 支撑盒裁剪与盒外波场

设 $B$ 为包含所有 $\chi_j\ne0$ 节点的方形盒，$O$ 为其余网格。按 $B,O$ 重排未知量，由于 $\chi_O=0$，离散方程具有块结构

$$
\begin{pmatrix}
I-k^2K_{BB}D_{\chi,B}&0\\
-k^2K_{OB}D_{\chi,B}&I
\end{pmatrix}
\begin{pmatrix}t_B\\t_O\end{pmatrix}
=\begin{pmatrix}b_B\\b_O\end{pmatrix}.
\tag{10}
$$

其中 $D_{\chi,B}$ 是以盒内反差为对角元的矩阵，$K_{OB}$ 从盒内源点传播到盒外目标点。第一行独立确定 $t_B$，代入第二行即得 $t_O=b_O+k^2K_{OB}D_{\chi,B}t_B$，因此裁剪只缩小联立求解的区域，仍可恢复非零的盒外波场。

取活动节点包围矩形的长边节点数加 8 后向上取偶数，作为方盒每轴节点数 $m$；将方盒居中放置，若越过全网格边缘则平移回网格内。因此 4 层只是选定盒尺寸时的目标余量，实际还需检查盒边到活动节点的最小距离。小盒沿用原步长，并从**原权重表**截取 $2m\times2m$ 的相对位移权重，从而使所得矩阵严格对应式（10）的子块；若在小方形中另选截断半径并重新求积，有限网格下便不再保证权重逐项相同。

## 三、使用 GMRES 迭代求解

### 3.1 从残差最小化到 Arnoldi 小型最小二乘

以下简写 $A=I-k^2K_{BB}D_{\chi,B}$，$b=b_B$。虽然 $A$ 是稠密矩阵，对给定向量 $v$ 只需计算

$$
f=\chi_B\odot v,\qquad p=K_{BB}f,\qquad Av=v-k^2p .
\tag{11}
$$

中间一步用式（9）的盒内版本，每轴 FFT 长度为 $2m$。尽管用了 FFT，仍需线性求解器：FFT 只能快速传播**已知**密度，而密度 $\chi_B\odot t_B$ 中含有未知总场，且空间变化的材料乘法会耦合不同的 Fourier 模态，因此式（2）整体不能直接在频域按点相除求解。

给定初始猜测 $t_0$，定义 $r_0=b-At_0$、$\beta=\|r_0\|_2$。若 $\beta=0$ 即得解，否则从 $v_1=r_0/\beta$ 出发。普通 GMRES 在仿射空间 $t_0+\mathcal K_j(A,r_0)$ 中选取残差最小的向量，其中

$$
\mathcal K_j(A,r_0)=\operatorname{span}\{r_0,Ar_0,\ldots,A^{j-1}r_0\}.
$$

浮点计算中反复乘以 $A$ 生成的向量可能近乎共线，因而采用 Arnoldi 过程逐列生成正交基：已知 $v_1,\ldots,v_j$ 时，先令 $z=Av_j$，依次对 $\ell=1,\ldots,j$ 执行

$$
h_{\ell j}=v_\ell^*z,\qquad z\leftarrow z-h_{\ell j}v_\ell .
$$

这里 $^*$ 表示共轭转置，复波场的内积需要取共轭。置 $h_{j+1,j}=\|z\|_2$，非零时取 $v_{j+1}=z/h_{j+1,j}$。把每步的分解写成列并排起来，得到 Arnoldi 关系

$$
AV_j=V_{j+1}\bar H_j,\qquad
V_j=[v_1,\ldots,v_j],\qquad
\bar H_j\in\mathbb C^{(j+1)\times j}.
$$

令 $t_j=t_0+V_j y$。由 $r_0=\beta v_1$ 及 $V_{j+1}$ 的列正交归一性，有

$$
\begin{aligned}
b-At_j
&=r_0-AV_jy
=V_{j+1}(\beta e_1-\bar H_jy),\\
y_j&=\arg\min_{y\in\mathbb C^j}\|\beta e_1-\bar H_jy\|_2,\qquad
t_j=t_0+V_jy_j .
\end{aligned}
\tag{12}
$$

其中 $e_1$ 是第一个坐标单位向量。这样每个新方向只需一次大算子乘法，残差最小化在 $(j+1)\times j$ 的小矩阵上进行，可用 Givens 旋转逐列更新 QR 分解；若 $h_{j+1,j}=0$，已有子空间封闭，直接求解当前小问题并检查残差即可。重启 GMRES 在达到规定长度后以当前 $t_j$ 为新初值重建基，以控制向量存储开销（[Saad 与 Schultz，GMRES 原论文](https://doi.org/10.1137/0907058)）。

### 3.2 Ying 型稀疏预条件器

FFT 降低的是单次 $Av$ 的代价；高波数下若需几百次迭代，总成本仍很可观。Ying 预条件器的想法是寻找局部行组合，使远处源点在这些行上的贡献尽量抵消，从而得到一个可稀疏分解的近似系统（[Ying，稀疏预条件原论文](https://arxiv.org/abs/1408.4495)）。

取盒内节点 $p$，用 $\mathcal N_p$ 表示其 $3\times3$ 邻域在盒内的部分。将候选远源 $j$ 在该邻域产生的响应列 $(w_{i-j})_{i\in\mathcal N_p}$ 并排为矩阵 $K_{\rm far}$，求一个单位复行向量

$$
\alpha=\arg\min_{\|a\|_2=1}\|aK_{\rm far}\|_2 .
\tag{13}
$$

作奇异值分解 $K_{\rm far}=U\Sigma V^*$，有 $\|aK_{\rm far}\|_2=\|(aU)\Sigma\|_2$，取最小奇异值对应的左奇异向量共轭转置 $\alpha=u_{\min}^*$ 即恰好达到式（13）的最小值。实现时对高瘦矩阵 $K_{\rm far}^*$ 分块做薄 QR，再对小三角因子做 SVD，避免一次存下全部远源列。利用平移不变性，同类位置可共用模板：内部一类有 9 个邻点，四条开边各一类有 6 个邻点，四个角各一类有 4 个邻点；远源位移取邻域以外的候选列，边界类还利用反差为零的缓冲层。

将 $\alpha$ 放入矩阵 $Q$ 的第 $p$ 行，即 $Q_{p,\mathcal N_p}=\alpha$。用 $Q$ 左乘 $A$，乘积 $QA$ 的第 $(p,j)$ 个元素为

$$
(QA)_{pj}
=Q_{pj}-k^2\left(\sum_{\ell\in\mathcal N_p}
              Q_{p\ell}w_{\ell-j}\right)\chi_j .
\tag{14}
$$

当 $j$ 在远处时，括号正是式（13）尽量压小的数；当 $j\in\mathcal N_p$ 时，则直接由原始近场权重算出。定义 $\eta=\alpha K_{\mathcal N_p,\mathcal N_p}$，保留近场项形成稀疏矩阵

$$
P_{pj}=
\begin{cases}
Q_{pj}-k^2\eta_j\chi_j,&j\in\mathcal N_p,\\
0,&j\notin\mathcal N_p .
\end{cases}
$$

这里 $\eta_j$ 以该邻域内的节点编号索引。本实现要求盒边缘至少两层节点反差严格为零，因此边界行的近场材料项为零。$P$ 近似 $QA$，忽略远项产生的误差只进入预条件器。对 $P$ 作一次稀疏 LU 分解（本例用 COLAMD 列重排），每次给定 $r$ 先算 $Qr$，再通过三角回代解 $Pz=Qr$：

$$
\mathcal M r=z=P^{-1}Qr,\qquad
\mathcal M A-I=P^{-1}(QA-P).
$$

实际采用**左预条件 GMRES**：将第 3.1 节中的算子换成 $\mathcal M A$，初始残差换成 $\mathcal M(b-At_0)$；每次 Arnoldi 作用依次执行 $v\mapsto Av\mapsto\mathcal M(Av)$，小型最小二乘相应地最小化 $\|\mathcal M(b-At_j)\|_2$。最后独立重算原方程的相对残差

$$
\varepsilon_{\rm alg}=\frac{\|b-At_j\|_2}{\|b\|_2}.
$$

$\varepsilon_{\rm alg}$ 反映当前离散方程的求解程度，衡量连续波场精度还需考虑网格、求积和参考解。下例以盒内入射波为初值，重启长度为 40，最多 240 个内迭代，原方程求解的相对容差为 $10^{-8}$。固定波数和材料时，不同入射方向共用卷积权重、模板及稀疏分解。

## 四、算法总览与算例验证

### 4.1 伪代码流程

下述每个 FFT 均为二维变换。“取位移”沿两个轴按 $0,\ldots,s-1,-s,\ldots,-1$ 读取权重，返回每轴 $2s$ 个位置；“取前块”则从补零后的**场数组**截取左上角物理节点块，二者的索引对象不同。

~~~text
输入：背景波数 k、折射率 n(x)、入射方向集合、计算盒边长 L、每轴节点数 N
输出：各入射对应的全网格复散射场、两分量梯度和原方程残差

# A. 同一波数、网格和介质下只做一次
h ← L/N；采样 χ ← n² − 1；取 R = 1.5 L
m ← 活动矩形长边节点数加 8，再向上取偶数
B ← 按 §2.4 居中放置 m × m 方盒，越界时平移入界
检查 B 四边至少各有两层零反差节点，以构造稀疏预条件器
在每轴 4N 个点的频率网格上：
    ρ ← |ξ|
    当 |(ρ−k)R| ≤ 0.01，用可去奇点的展开求 S(ξ)
    其余点用截断核闭式求 S(ξ)
W ← 取位移(IFFT2(S), N)
Λ ← FFT2(W)
ΛB ← FFT2(取位移(W, m))
对 a = x, y：
    ξa' ← 第 a 方向的频率，将该方向的 Nyquist 导数因子置零
    Λa ← FFT2(取位移(IFFT2(i ξa' S), N))
Q, P ← 用盒内原始位移权重与 χ[B] 构造九类稀疏模板
LU ← 稀疏分解(P)

# B. GMRES 调用的两个算子
A作用(v)：
    f ← χ[B] ⊙ v
    p ← 取前块(IFFT2(ΛB ⊙ FFT2(把 f 补零到 2m × 2m)), m)
    返回 v − k² p
预条件(r)：
    用 LU 解 Pz = Qr，返回 z

# C. 对每个入射分别求解及重建
对每个方向 d：
    u_inc ← exp(i k d·x)；b ← u_inc[B]
    t, 状态 ← 左预条件GMRES(A作用, b, 初值=b, 预条件器=预条件)
    原残差 ← norm(b − A作用(t)) / norm(b)
    q ← 全网格复数零数组；q[B] ← k² χ[B] ⊙ t
    F ← FFT2(把 q 补零到 2N × 2N)
    u_s ← 取前块(IFFT2(Λ  ⊙ F), N)
    dx  ← 取前块(IFFT2(Λx ⊙ F), N)
    dy  ← 取前块(IFFT2(Λy ⊙ F), N)
    保存 u_s、dx、dy、状态、原残差
    如需总场，取 u = u_inc + u_s
~~~

其中梯度的计算利用了 Fourier 反演指数对 $x_a$ 求导产生的因子 $i\xi_a$，故可用 $i\xi_a\widehat G_{k,R}$ 生成导数权重（偶数网格的单个 Nyquist 模式取对称导数零值），且截断边缘在所有实际点对距离之外。对最终密度只需一次前向 FFT，再分别乘以三个核频谱并做三次逆 FFT，就能同时恢复场值和梯度。

### 4.2 双体算例

整个流程可分为三步：第一步只处理传播，给定 $k,L,N$ 后通过截断核的解析 Fourier 变换在 $(4N)^2$ 预计算网格上生成位移权重；第二步引入具体介质，基于第一步的权重裁剪支撑盒、在盒内装配预条件器，并针对每个入射求出盒内总场；第三步由第二步所得总场构造完整等效源 $k^2\chi u$，再利用第一步的传播权重将其传播到所有目标点，盒外密度为零，仍接收来自每个盒内源点辐射出的波。

以 $k=160$、入射角 $36^\circ$ 的二维双体散射为例。计算盒边长为 $2.5$，采用 $512^2$ 个节点；评分区域为 $[-1,1]^2$，宽度约为 51 个背景波长。两个穿透体的芯部折射率为 $0.45$ 和 $1.45$，材料在圆形过渡层上光滑接回背景。不同步骤对应的数组尺寸如下：

| 步骤 | 数组尺寸 | 实际用途 |
|---|---:|---|
| 生成积分权重 | $2048^2=(4N)^2$ | 预计算对角、近邻和远场的位移权重 |
| 盒内线性系统 | $254^2=m^2$ | 同时求出 64,516 个复总场值 |
| 每步盒内卷积 | $508^2=(2m)^2$ | 在零填充网格上计算 $Av$ 中的体势 |
| 最终全域重建 | $1024^2=(2N)^2$ | 逆变换后取回 $512^2$ 个节点的场和梯度 |

此次求解用了 60 个 GMRES 内迭代，原方程相对残差为 $3.83\times10^{-9}$。为评价波场精度，利用每个圆的径向对称性另建独立分波参考解：芯部用正则 Bessel 模态，平滑过渡层积分径向 ODE，圆外用外向 Hankel 模态，两圆通过圆柱波平移公式联立求解。参考解含模态截断和数值积分，因此下列数字表示相对于独立半解析参考场的误差。

将返回的复散射场及其两个已算出的梯度分量分别用五次张量积样条插值到同一组 Gauss 点，在这些点上计算参考场及其梯度。在评分域上令 $e=u_h^{\rm s}-u_{\rm ref}^{\rm s}$，对复数差积分，有

$$
\frac{\|e\|_{L^2}}{\|u_{\rm ref}^{\rm s}\|_{L^2}}\approx 0.00513\%,\qquad
\frac{\|e\|_{H_k^1}}{\|u_{\rm ref}^{\rm s}\|_{H_k^1}}\approx 0.00571\%,\qquad
\|v\|_{H_k^1}^2=\int_{[-1,1]^2}\bigl(|\nabla v|^2+k^2|v|^2\bigr)\,dx .
$$

固定返回场和精细分波参考，将每个二维面板的 Gauss 点从 $12\times12$ 改为 $8\times8$，两项数值分别为 $0.00516\%$ 和 $0.00579\%$。这里的 Gauss 积分仅用于评价已经算出的场；实际求解中，决定奇异体势离散的是式（8）的 VGF 权重，FFT 加快这些权重与密度的卷积，稀疏预条件器加快盒内自洽场的求解。
