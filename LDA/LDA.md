# LDA 算法分类问题实例

> 线性判别分析（Linear Discriminant Analysis）是有监督学习的分类算法，可以用于数据降维或分类。



## 一、单变量二分类

每个样本的特征只含一个变量 $x$，样本标签满足二项分布。且特征的条件分布是**等方差**的高斯分布。

即有：（:star: 注意两高斯分布的方差是相同的）
$$
\begin{aligned}
Y &\sim B(1, \phi) \\
X|Y=0 &\sim N(\mu_0, \sigma^2) \\
X|Y=1 &\sim N(\mu_1, \sigma^2) \\
\end{aligned}
$$
由贝叶斯公式，任意样本点属于某一分类的条件概率可以写成：
$$
\begin{aligned}
P(y=0|x) &= \frac{P(x|y=0)P(y=0)}{P(x|y=0)P(y=0) + P(x|y=1)P(y=1)} \\
P(y=1|x) &= \frac{P(x|y=1)P(y=1)}{P(x|y=0)P(y=0) + P(x|y=1)P(y=1)}
\end{aligned}
$$
为判断分类类别即需要判断上述概率大小，对比率取对数：
$$
\begin{aligned}
\ln \frac{P(y=0|x)}{P(y=1|x)} &= \ln \frac{P(x|y=0)}{P(x|y=1)} + \ln \frac{P(y=0)}{P(y=1)} \\
&= \ln \frac{\exp[{-\frac{(x-\mu_0)^2}{2\sigma^2}}]}{\exp[{-\frac{(x-\mu_1)^2}{2\sigma^2}}]} + \ln \frac{1-\phi}{\phi} \\
&= \frac{(x-\mu_1)^2}{2\sigma^2} - \frac{(x-\mu_0)^2}{2\sigma^2} + \ln \frac{1-\phi}{\phi} \\
&= \frac{\mu_0 - \mu_1}{\sigma^2}\cdot x - \frac{\mu_0^2 - \mu_1^2}{2\sigma^2} + \ln \frac{1-\phi}{\phi} \\
&= \delta_0(x) - \delta_1(x)
\end{aligned}
$$
其中判别函数 $\delta_0(x), \delta_1(x)$ 为:  
$$
\begin{aligned}
\delta_0(x) &= \frac{\mu_0}{\sigma^2} x - \frac{\mu_0^2}{2\sigma^2} + \ln(1-\phi) \\
\delta_1(x) &= \frac{\mu_1}{\sigma^2} x - \frac{\mu_1^2}{2\sigma^2} + \ln(\phi) \\
\end{aligned}
$$
因此 $x$ 分类标签 $K$ 为：
$$
K = \mathop{\arg\max}_k\{ \delta_k(x)  \} \\
$$


## 二、推广至多样本多分类

设 $x$ 有 $M$ 个维度，样本的特征应该来源于等协方差矩阵的 $M$ 维高斯分布。
$$
P(x|y=t) = \frac{1}{\sqrt{(2\pi)^M \det \Sigma}} \exp\left[-\frac{1}{2} (x-\mu_t)\Sigma^{-1} (x-\mu_t)^T \right]
$$
设样本的分类标签总数为 $K$，各类别的概率为 $p_k$，自然的 $\sum p_k = 1$.

对任意两个不同类别 $t_1, t_2$，导出判别函数：
$$
\begin{aligned}
\ln \frac{P(x|y=t_1)}{P(x|y=t_2)} &= \ln \frac{\exp\left[ -\frac{1}{2}(x-\mu_{t_1})\Sigma^{-1} (x-\mu_{t_1})^T \right]}{\exp\left[-\frac{1}{2} (x-\mu_{t_2})\Sigma^{-1} (x-\mu_{t_2})^T \right]} + \ln \frac{p_{t_1}}{p_{t_2}} \\
&= (x-\frac{1}{2}\mu_{t_1})\Sigma^{-1} \mu_{t_1} + \ln p_{t_1} - (x-\frac{1}{2}\mu_{t_2})\Sigma^{-1} \mu_{t_2} + \ln p_{t_2}
\end{aligned}
$$
由上述推导，类别 $k$ 的判别函数为：
$$
\begin{aligned}
\delta_k(x) &= (x-\frac{1}{2}\mu_{k})\Sigma^{-1} \mu_{k} + \ln p_{k} \\
&= x\Sigma^{-1} \mu_{k} - \frac{1}{2}\mu_{k}\Sigma^{-1} \mu_{k} + \ln p_{k}
\end{aligned}
$$
因此 $x$ 分类标签为：
$$
\mathop{\arg\max}_k\{ \delta_k(x)  \} \\
$$
判别函数中的参数由数据估计得到：
$$
\begin{aligned}
\hat{\mu}_k &= \frac{1}{N_k}\sum_{x\in C_k} x_k \\
\hat{p}_k &= \frac{N_k}{N} \\
\hat{\Sigma} &= \frac{1}{N-K}\sum_{k} \sum_{x\in C_k} (x-\hat{\mu}_k) (x-\hat{\mu}_k)^T
\end{aligned}
$$


## 三、实例

### 3.1 生成分类数据集

```python
# 计算均值
def compute_means(k, radius):
    assert(k >= 1 and isinstance (k, int)), "k must be an Integer and need k >= 1"
    assert(radius > 0), "radius must > 1"
    theta = [2*np.pi*i/k for i in range(k)]
    x = np.cos(theta)
    y = np.sin(theta)
    cor = radius * np.stack((x, y), axis=1)
    return cor

# 计算协方差矩阵
def compute_cov_mat(ratio, rotation):
    theta = rotation * 2 * np.pi / 360
    R = np.array([[np.cos(theta), -np.sin(theta)], [np.sin(theta), np.cos(theta)]])
    S = np.array([[ratio, 0], [0, 1]])
    A = R.dot(S)
    sigma = A.dot(A.T)
    return sigma

# 生成数据和标签
def make_data(k, num_instances, radius, ratio):
    means = compute_means(k, radius)
    num_each_class = int(num_instances / k)
    data_matrix = np.empty((0, 2))
    targets = np.empty((0, 2))
    
    for i in range(k-1):
        rotation = np.random.rand() * 360
        cov_matrix = compute_cov_mat(ratio, rotation)
        X = np.random.multivariate_normal(means[i], cov_matrix, num_each_class, 'raise')
        data_matrix = np.concatenate((data_matrix, X))
        targets = np.append(targets, i*np.ones(num_each_class))
    
    num_each_class = num_instances - (k-1) * num_each_class
    rotation = np.random.rand() * 360
    cov_matrix = compute_cov_mat(ratio, rotation)
    X = np.random.multivariate_normal(means[-1], cov_matrix, num_each_class, 'raise')
    data_matrix = np.concatenate((data_matrix, X))
    targets = np.append(targets, (k-1)*np.ones(num_each_class))
    
    targets = targets.astype(int)
    return data_matrix, targets

data_matrix, targets = make_data(5, 500, 10, 2)
plt.figure(figsize=(5, 5))
plt.scatter(data_matrix[:, 0], data_matrix[:, 1], c=targets)
plt.show()
```

![image-20220809114132549](https://gitee.com/ZJunSong/typora-documents/raw/markdown-picture/Images/202208091145347.png)

### 3.2 实现LDA算法

```python
def fit_LDA(data_matrix, targets):
    features = data_matrix.shape[1]
    num_classes = len(set(targets))
    # total number
    N = len(targets)

    data = dict().fromkeys(set(targets))
    for i in range(num_classes):
        data[i] = data_matrix[targets==i]
    # compute the means
    mu = {x: np.zeros((0, features)) for x in set(targets)}
    for i in range(num_classes):
        mu[i] = np.mean(data[i], axis=0)
    # compute pk
    p = {x: 0 for x in set(targets)}
    for i in range(num_classes):
        p[i] = len(data[i]) / N
    # compute sigma MATRIX
    S_total = np.zeros((features, features))
    sigma = np.zeros((features, features))
    for k in range(num_classes):
        sigma = np.zeros((features, features))
        for x in data[k]:
            delta = np.array([x-mu[k]])
            sigma += delta.T @ delta
        S_total += sigma
    S_total /= (N - num_classes)
    inv_S = np.linalg.inv(S_total)
    mean = np.zeros((num_classes, features))
    for i in mu:
        mean[i] = mu[i]
    # coef
    uk = inv_S @ mean.T
    d = - (1/2) * np.diagonal(mean @ inv_S @ mean.T) 
    for i in range(num_classes):
        d[i] += np.log(p[i])
        
    params = {'uk': uk, 'd': d}
    return params

params = fit_LDA(data_matrix, targets)
```

### 3.3 测试

```python
def test_LDA(data_matrix, params):
    predictions = []
    uk = params['uk']
    d = params['d']
    for x in data_matrix:
        new_x = x @ uk + d
        predictions.append(np.argmax(new_x))
    return predictions

predictions = test_LDA(data_matrix, params)
print(predictions)
```

结果：

```python
[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4]
```

判断分类区域：

```python
def make_grid(a, b, density=100):
    data = np.empty((0, 2))
    d = int(np.sqrt(density))
    for x in np.linspace(-a/2, a/2, d):
        for y in np.linspace(-b/2, b/2, d):
            data = np.concatenate((data, np.array([x, y]).reshape(1,2)))
    return data

grid_data = make_grid(30,30, density=4900)

pre = test_LDA(grid_data, params)
plt.figure(figsize=(5, 5))
plt.scatter(grid_data[:, 0], grid_data[:, 1], c=pre)
plt.show()
```

![image-20220809114443763](https://gitee.com/ZJunSong/typora-documents/raw/markdown-picture/Images/202208091144823.png)

