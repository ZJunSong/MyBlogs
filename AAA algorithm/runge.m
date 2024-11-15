% Runge's Phenomenon
f = @(x) 1 ./ (1 + 25 * x.^2);

n = 12; 
x_interp = linspace(-1, 1, n);

x_plot = linspace(-1, 1, 200);
y_plot = f(x_plot);


y_interp = zeros(size(x_plot));
for i = 1:n
    L = ones(size(x_plot)); % Lagrange basis polynomials
    for j = [1:i-1, i+1:n]
        L = L .* (x_plot - x_interp(j)) / (x_interp(i) - x_interp(j));
    end
    y_interp = y_interp + f(x_interp(i)) * L; % f(x_interp) is y_0
end

% Plot the true function and the interpolation polynomial
figure;
plot(x_plot, y_plot, 'b'); % Plot true function
hold on;
plot(x_plot, y_interp, 'r--'); % Plot interpolated polynomial
scatter(x_interp, f(x_interp), 20, 'filled', 'k'); % Show interpolation points
legend('True Function', 'Lagrange Interpolation', 'Interpolation Points');
title(['Runge''s Phenomenon with n = ', num2str(n)]);
xlabel('x');
ylabel('f(x)');
grid on;
hold off;
