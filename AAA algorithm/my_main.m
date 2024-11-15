

Z = exp(1i * linspace(0, 2*pi, 1000)); % 自变量为单位圆

F = @(z) tan(z) ./ (1 - 16 * z.^4);

plot(F(Z))
axis('equal')

[r,pol,res,zer,z,f,w,errvec] = aaa(F, Z);

plot(pol, '.')
axis('equal')


% [r,pol,res,zer,z,f,w,errvec] = aaa(F,Z);
% 
% plot(Z, F(Z), 'r.', 'DisplayName', 'true value')
% hold on
% plot(Z, r(Z), 'b-.', 'DisplayName', 'approx value')
% legend()

