// mm
part = "b1s";
n1 = 0;
n0 = 44;

w0 = 1778;
h0 = 863.6;
n2 = 80;
t0 = 12;
ds = 3;
r1 = 0;
r2 = 0.8;

k1 = [
  [[620,600,385,300,450,580],[14,20,24,24,20,16]],
  [[850,700,660,800,960,1000],[18,22,20,12,0,0]],
  [[720,600,575,690,840,960],[6,13,15,13,8,0]],
  [[210,345,225,120,190,260],[16,19,17,15,14,12]],
  [[400,430,450,490,650,900],[0,0,4,14,20,20]]];
k2 = [70,160,70,3,65,115];
s1 = 24;
s2 = 105;

m1 = 5;
m2 = 40;
h1 = 28;
d1 = 23;
y1_ = 200;
y2_ = 700;
d2 = 8;
c1 = 0.2;
d3 = 8;
e1 = 4;
e2 = 12;
e3 = 9;
c2 = 0.4;

y3_ = 21;
d4 = 4.5;
d5 = 8.5;
d6 = 3;

$fn = 36;
p0 = w0 / n2;
w1 = t0 + 2*c1;
z0 = d2;
eps = 0.02;

assert(n0 >= 0 && n0+4 < n2);
assert(n1 >= 0 && n1 < 5);
assert(p0 > w1+2);
assert(d5/2 + w1/2 < p0/2);
assert(c1 >= 0);
assert(d2 > 0 && d1 > d2);
assert(y1_ > max([for(i=[0:n2-1]) f_b(i)]) + r1);
assert(min([for(i=[0:n2-1], r=[y1_,y2_], d=[0:4:h1])
       f_d(i,r+d)]) >= d1+5);
assert(max([for(i=[0:n2-1], y=[0:8:h0]) f_d(i,y)]) <= 76.2);
assert(e3 > d3);
assert(e2+d3 < h1 && d3 < d1-d2);
assert(min([for(i=[0:n2-1], d=[-e3:4:h1])
       f_d(i,y2_+d)]) - d2-d3-c2 >= 15);
assert(h1 > y3_ + d5/2);

module s_a() {
    translate([-w1/2,-eps,d2])
        cube([w1,h1+2*eps,d1-d2+eps]);
}

module s_b(x) {
    translate([x,y3_,-eps])
        cylinder(h=d1+2*eps,d=d4);
    translate([x,y3_,d1-d6])
        cylinder(h=d6+eps,d=d5);
}

module s_c(w,q5)
    translate([-w/2,0,0]) rotate([90,0,90]) linear_extrude(height=w) polygon(q5);

module s_d()
    s_c(w1+0.4, [[e1,d2-0.2],[e2-0.2,d2-0.2],
        [e2+d3,d2+d3],[e1,d2+d3]]);

module s_e()
    translate([0,y2_,0])
        s_c(t0+1, let(z=d2+d3+c2, lo=e1-e3-1)
            [[lo,d2-1],[e2-1,d2-1],[e2+d3+c2,z],[lo,z]]);

module g_b(n,q1=false) {
    if(q1) for(i=[0:n-1]) translate([(i+0.5)*p0,0,0]) s_d();
    width = n*p0;
    difference() {
        cube([width,h1,d1]);
        for(i=[0:n-1])
            translate([(i+0.5)*p0,0,0]) s_a();
        for(j=[1:n-1])

                s_b(j*p0);
    }
}

function f_u(i) = (i+0.5)/n2;
function f_b(i) = max(0,f_c(k2,f_u(i)));
function f_d(i,y) = f_z(i,y);

function f_c(v,x) = let(n=len(v)-1, k=min(n-1,floor(x*n)), t=x*n-k,
    b=v[k], c=v[k+1], a=k>0?v[k-1]:2*b-c, d=k<n-1?v[k+2]:2*c-b)
    b + t*(c-a + t*(2*a-5*b+4*c-d + t*(3*(b-c)+d-a)))/2;
function f_k(f,x,y) = let(d=y-f_c(f[0],x), w=d<0?s1:s2)
    max(0,f_c(f[1],x))*exp(-pow(d/w,2));
function f_s(x,y,k=0) = k==len(k1) ? 0 : f_k(k1[k],x,y)+f_s(x,y,k+1);
function f_z(i,y) =
    37 + 4*sin(300*f_u(i)+160*y/h0) + f_s(f_u(i),y);

function f_e(t) = t>=r1 ? 1 : sqrt(max(0,1-pow(1-t/r1,2)));
function f_r(i,y) =
    let(q3=z0+8, e=f_e(min(y-f_b(i),h0-y)))
    q3 + (f_d(i,y)-q3)*e;

module g_p(i,y0,y1) {
    q4 = [0:1.5:r1];
    ys = concat([for(d=q4) if(y0+d<(y0+y1)/2) y0+d],
        [for(y=[y0+r1+ds:ds:y1-r1-1]) y],
        [for(d=[r1:-0.5:0]) if(d%1.5==0 && y1-d>(y0+y1)/2) y1-d]);
    h = t0/2; q = r2; ns = 5; m = 2+2*ns; n = len(ys);
    pts = [for(y=ys) let(z=f_r(i,y)) each concat(
        [[-h,y,z0],[h,y,z0]],
        [for(k=[0:ns-1]) let(a=90*k/(ns-1)) [h-q+q*cos(a),y,z-q+q*sin(a)]],
        [for(k=[0:ns-1]) let(a=90+90*k/(ns-1)) [-h+q+q*cos(a),y,z-q+q*sin(a)]])];
    faces = concat([[for(k=[m-1:-1:0]) k]], [[for(k=[0:m-1]) (n-1)*m+k]],
        [for(s=[0:n-2],k=[0:m-1]) let(a=s*m+k,b=s*m+(k+1)%m) each [[a,b,a+m],[b,b+m,a+m]]]);
    polyhedron(points=pts,faces=faces,convexity=10);
}

module g_a(i) {
    difference() { g_p(i,f_b(i),h0); s_e(); }
}

module g_c(i) {
    difference() {
        g_p(i,y2_-18,y2_+h1+6);
        s_e();
    }
}

module o_a(i, q2=false) {
    translate([100,q2 ? -(y2_-18) : -f_b(i),
               t0/2])
        rotate([0,-90,0])
            if(q2) g_c(i); else g_a(i);
}

module o_b(n,q1) {
    translate([h1,0,0])
        rotate([0,0,90]) g_b(n,q1);
}

if(part=="b1s") o_b(m1,true);
else if(part=="b2s") o_b(m1,false);
else if(part=="b1") o_b(m2,true);
else if(part=="b2") o_b(m2,false);
else if(part=="c0") o_a(n0+n1,true);
else if(part=="a") o_a(n0+n1);
else assert(false);
