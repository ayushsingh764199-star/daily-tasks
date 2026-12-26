#include <math.h>
#define N 3072
// tops: highest point per 25 cm cell; body: something solid between .45 and 1.75 m above the ground
void tri(const float*P,int n,const float*G,float*top,unsigned char*body){
 for(int t=0;t<n;t++){const float*a=P+t*9,*b=a+3,*c=a+6;float ax=(a[0]+384)*4,az=(a[2]+512)*4,bx=(b[0]+384)*4,bz=(b[2]+512)*4,cx=(c[0]+384)*4,cz=(c[2]+512)*4;
  float L=fmaxf(fmaxf(hypotf(bx-ax,bz-az),hypotf(cx-bx,cz-bz)),hypotf(cx-ax,cz-az));float V=fmaxf(fmaxf(fabsf(a[1]-b[1]),fabsf(b[1]-c[1])),fabsf(a[1]-c[1]))*4;
  int k=(int)ceilf(fmaxf(L,V)*1.6f)+1;if(k>400)k=400;
  for(int i=0;i<=k;i++)for(int j=0;j<=k-i;j++){float u=(float)i/k,v=(float)j/k,w=1-u-v;float x=ax*w+bx*u+cx*v,z=az*w+bz*u+cz*v,y=a[1]*w+b[1]*u+c[1]*v;int X=(int)x,Z=(int)z;if(X<0||Z<0||X>=N||Z>=N)continue;long q=(long)Z*N+X;if(y>top[q])top[q]=y;float h=y-G[q];if(h>.45f&&h<1.75f)body[q]=1;}}
}
