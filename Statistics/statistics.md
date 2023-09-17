# 常见分布

>  总结常见分布

## 一、连续分布

### 正态分布

> 随机变量影响因素很多但影响程度都很小时，近似服从正态分布

$$
X \sim \mathcal{N}(\mu, \sigma^2) \\
p(x) = \frac{1}{\sqrt{2\pi}\sigma} e^{-\frac{(x-\mu)^2}{2\sigma^2}},\ x \in \R^1 \\
\mathbb{E}(X) = \mu,\ \mathbb{D}(X) = \sigma^2
$$

### 均匀分布

> 在区间$[a,b]$中随机采样的结果服从均匀分布

$$
X\sim \mathcal{U}(a, b) \\
p(x) = \frac{1}{b-a},\ x \in [a, b] \\
\mathbb{E}(X) = \frac{b-a}{2},\ \mathbb{D}(X) = \frac{1}{12}(b-a)^2
$$

### 指数分布

> 排队模型中两次服务的等待时间服从指数分布，是连续分布中唯一具有"无记忆性"的分布

$$
X\sim Exp(\lambda),\ \lambda > 0 \\
p(x) = \lambda e^{-\lambda x},\ x \ge 0 \\
\mathbb{E}(X) = \frac{1}{\lambda},\ \mathbb{D}(X) = \frac{1}{\lambda^2}
$$

### $\Gamma$ 分布

> 又称Erlang分布，是指数分布的推广，独立情况下对第二个参数可加
> $\Gamma(r) = \int_0^{+\infty} x^{r-1}e^{-x}dx$

$$
X \sim \Gamma(\lambda, r),\ \lambda > 0, r > 0 \\
p(x) = \frac{\lambda^r}{\Gamma(r)}x^{r-1}e^{-\lambda x},\ x \ge 0 \\
\mathbb{E}(X) = r\lambda,\ \mathbb{D}(X) = r^2\lambda
$$

 ### Cauchy 分布

> 期望和方差不存在的分布

$$
p(x) = \frac{1}{\pi} \frac{1}{1+(x-\theta)^2},\ x \in \R^1, \theta \in \R^1
$$

### $\chi^2$ 分布

> $\xi_i \sim \mathcal{N}(0, 1), i = 1,\cdots, n$ 
> $\Gamma(1,n/2) = \chi^2(n)$

$$
X = \sum_{i=1}^n (\xi_i)^2 \sim \chi^2(n),\ n\in \Z^* \\
\mathbb{E}(X) = n,\ \mathbb{D}(X) = 2n
$$



## 二、离散分布

### 二项分布

> 单次实验成功率为$p$，n次实验中成功X次

$$
X \sim B(n, p),\ n > 0, p \in (0, 1) \\
p(k) = C_n^kp^k(1-p)^{n-k}, k \le n \\\
\mathbb{E}(X) = np,\ \mathbb{D}(X) = np(1-p)
$$

### 泊松分布

> 泊松分布的参数$\lambda$是单位时间(或单位面积)内随机事件的平均发生次数， 泊松分布适合于描述单位时间内随机事件发生的次数。

$$
X \sim P(\lambda), \lambda > 0 \\
p(k) = \frac{\lambda^k}{k!}e^{-\lambda}, k \ge 0 \\
\mathbb{E}(X) = \lambda,\ \mathbb{D}(X) = \lambda
$$









