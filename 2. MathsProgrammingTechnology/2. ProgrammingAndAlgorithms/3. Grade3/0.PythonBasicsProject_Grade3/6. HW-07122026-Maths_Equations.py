# From Maths HW 07122026
import math

# Code for "x" and "y" in "ax + by = c; dx + ey = f"
def equation(a, b, c, d, e, f):
    x = ((c * e) - (f * b)) / ((a * e) - (d * b))
    y = ((a * f) - (c * d)) / ((a * e) - (d * b))
    print("x = " + str(x))
    print("y = " + str(y))
    print("Verified:", verification(a,b,c,d,e,f,x,y))
    return x, y

def verification(a, b, c, d, e, f, x, y):
    print(a * x + b * y, c, d * x + e * y, f)
    return (a*x + b*y == c) and (d*x + e*y == f)
    #return math.isclose(a*x + b*y, c) and math.isclose(d*x + e*y, f)

equation(4, 5, 23, 6, 7, 33) # x = 2, y = 3 -> worked
test_2 = equation(4, 10, 66, 3, 6, 42) # x = 4, y = 5 -> worked
test_3 = equation(3, 7, 29, 6, 4, 38) # x = 5, y = 2 -> worked
test_4 = equation(4, 2, 30, 3, 4, 40) # x = 4, y = 7 -> worked
test_5 = equation(3, 7, 39, 4, 5, 39) # x = 6, y = 3 -> worked
