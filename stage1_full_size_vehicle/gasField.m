function C = gasField(x, y, xs, ys, C0, sigma)
d2 = (x - xs).^2 + (y - ys).^2;
C  = C0 * exp(-d2 / (2*sigma^2));
end