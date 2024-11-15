# 第二章Helmholtz方程

> 参考书籍：Inverse Acoustic and Electromagnetic Scattering Theory（4th edition）

## 2.3 球谐函数

### 定义：

球谐函数指的是满足以下性质，定义在单位球上的 $n$ 阶多项式：
$$
\begin{align} 
& (调和性): \Delta u = 0 \\
& (同质性): u(tx) = t^r u(x)
\end{align}
$$

### 性质定理：

> Theorem 2.7：恰有 $2n+1$ 个线性独立的 $n$ 阶球谐函数.

### 探究过程：

一般来说习惯在极坐标下探究球谐函数，为此先引入 $n$ 阶勒让德多项式 $P_n(x)$.
$$
\begin{align}
& P_0(t) = 1 \\
& P_1(t) = t \\
& (n+1)P_{n+1}(t) - (2n+1)P_n(t) + nP_{n-1}(t) =0
\end{align}
$$
随后引入**连带勒让德多项式** $P_n^m(t)$ 并由此得到球谐函数 $Y_n^m(t)$ 的表达。
$$
\begin{align}
P_n^m(t) = (1-t^2)^{m/2} \frac{d^m P_n(t)}{dt^m},\ m = 0,1,\cdots,n &\\
Y_n^m(\theta, \varphi) = P_n^m(\cos \theta) e^{im\varphi},\ m = 0,1,\cdots,n &\\
\end{align}
$$

### 球谐函数表达：

证明了如上得到的球谐函数的正交性后导出一个重要定理：

> Theorem 2.8:
> $$
> Y_n^m(\theta, \varphi) = \sqrt{\frac{2n+1}{4\pi} \frac{(n-|m|)!}{(n+|m|)!}}\ P_n^{|m|}(\cos \theta) e^{im\varphi},\ m = -n, \cdots, 0 ,\cdots, n
> $$
> 构成了球面可积函数空间 $L^2(\mathbf{S^2})$ 的 $2n+1$ 个完备正交基.



## 2.4 球贝塞尔函数

### 探究过程：

寻找Helmholtz方程如下形式的解时：
$$
u(x) = f(k|x|)Y_n(\hat{x})
$$
发现径向函数 $f$ 应该满足如下的Bessel方程：
$$
t^2 f''(t) + 2tf'(t)+[t^2-n(n+1)]f(t)=0
$$
上述方程有两个独立的基本解(球Bessel函数和球Neumann函数)：
$$
j_n(t) = \sum_{p=0}^\infty \frac{(-1)^p t^{n+2p}}{2^p p! (2n+2p+1)!!}
$$

$$
y_n(t) = -\frac{(2n)!}{2^nn!} \sum_{p=0}^\infty \frac{(-1)^p t^{2p-n-1}}{2^p p! (1-2n)(3-2n)\cdots(2p-1-2n)}
$$

 且有球Hankel函数：
$$
h^{(1,2)}_n = j_n \pm iy_n
$$

### 球贝塞尔函数表达：

> Theorem 2.10:
> $$
> u_n(x) = j_n(k|x|) Y_n\left(\frac{x}{|x|} \right)
> $$
> is an entire solution to the Helmholtz equation.
> $$
> v_n(x) = h^{(1)}_n(k|x|) Y_n\left(\frac{x}{|x|} \right)
> $$
> is a radiating solution to the Helmholtz equation in $\R^3 \textbackslash \{0\} $.



