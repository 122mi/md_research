% Octave 冒烟测试：版本、LJ 势能、非线性方程求解
printf("Octave %s\n", version());

% Lennard-Jones 二聚体在平衡位置附近的势能
r = 1.122462;                       % 2^(1/6)
E = 4 * (r^-12 - r^-6);
printf("LJ(%g) = %.6f\n", r, E);
assert(abs(E + 1.0) < 1e-4);

% fsolve 求解 x^3 - 2x - 5 = 0
[x, fval, info] = fsolve(@(x) x.^3 - 2*x - 5, 2);
assert(info == 1);
printf("fsolve root = %.8f (residual %.2e)\n", x, fval);

% 矩阵运算
A = [4 -1 0; -1 4 -1; 0 -1 4];
printf("eig(A) = %s\n", mat2str(eig(A)', 6));

disp("OCTAVE_SMOKE_OK");
