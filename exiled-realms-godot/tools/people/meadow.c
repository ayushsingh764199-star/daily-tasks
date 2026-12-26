// Where every plant in the open land stands. gcc -O3 -march=native -ffast-math -shared -fPIC meadow.c -o meadow.so -lm
#include <math.h>
#include <stdlib.h>
#include <stdint.h>
#define N 768
static uint32_t st=77; static float rf(){ st^=st<<13; st^=st>>17; st^=st<<5; return (st>>8)/16777216.f; }
static float rr(float a,float b){ return a+(b-a)*rf(); }
static float hs(int x,int y,int s){ uint32_t h=x*374761393u+y*668265263u+s*2147483647u; h=(h^(h>>13))*1274126177u; return ((h^(h>>16))&0xffffff)/16777216.f; }
static float ns(float x,float y,int s){ float t=0,a=.55; for(int o=0;o<3;o++){ int i=floorf(x),j=floorf(y); float u=x-i,v=y-j; u=u*u*(3-2*u); v=v*v*(3-2*v); float p=hs(i,j,s+o)*(1-u)+hs(i+1,j,s+o)*u,q=hs(i,j+1,s+o)*(1-u)+hs(i+1,j+1,s+o)*u; t+=a*(p*(1-v)+q*v); a*=.5; x=x*2.03+5; y=y*2.03+9; } return (t/.9625f-.5f)*2.f; }
static float ss(float a,float b,float x){ float t=(x-a)/(b-a); t=t<0?0:t>1?1:t; return t*t*(3-2*t); }
static float cl(float x,float a,float b){ return x<a?a:x>b?b:x; }
#define HH(i,j) h[(j)*N+(i)]
int meadow(const float*h,const float*w,const float*s,int ns_,uint8_t*out,int*cellof,int max){ // s: x z r hx hz c s
  int G=N/8+1; int*head=malloc(G*G*4),*nx=malloc(ns_*4*9),*id=malloc(ns_*4*9),k=0; for(int i=0;i<G*G;i++)head[i]=-1;
  for(int i=0;i<ns_;i++){ const float*q=s+i*7; float R=(q[2]>0?q[2]:hypotf(q[3],q[4]))+1.6f; int a=cl((q[0]-R+384)/8,0,G-1),b=cl((q[0]+R+384)/8,0,G-1),c=cl((q[1]-R+512)/8,0,G-1),d=cl((q[1]+R+512)/8,0,G-1); (void)R; for(int y=c;y<=d;y++)for(int x=a;x<=b;x++){ static int cap=0; if(k>=ns_*9)break; id[k]=i; nx[k]=head[y*G+x]; head[y*G+x]=k++; cap++; } }
  int n=0;
  for(int pass=0;pass<2;pass++){ float step=pass?.60f:.44f; for(int iz=-476/step;iz<220/step;iz++)for(int ix=-346/step;ix<346/step;ix++){
    float x=(ix+rf())*step,z=(iz+rf())*step; int old=fabsf(x)<72&&z>-236&&z<56; if(old==pass)continue; int i=(int)floorf(x)+384,j=(int)floorf(z)+512,q=j*N+i; float fx=x-floorf(x),fz=z-floorf(z),y=(HH(i,j)*(1-fx)+HH(i+1,j)*fx)*(1-fz)+(HH(i,j+1)*(1-fx)+HH(i+1,j+1)*fx)*fz;
    float road=w[q*4],fo=w[q*4+1],ar=w[q*4+2],sl=hypotf(HH(i+1,j)-HH(i-1,j),HH(i,j+1)-HH(i,j-1))*.5f; if(y<-.75f)continue; int shore=y<-.28f;
    float clear=(1-ss(.10,.55,road))*(1-ss(.05,.5,ar))*(1-ss(.6,.95,sl)); if(pass&&!shore)clear*=.50f+.55f*ss(-.45,.35,ns(x*.03f,z*.03f,40)); if(rf()>clear*(.97f+(.74f-.97f)*fo))continue;
    if(x>139&&x<181&&fabsf(z-88)<1.9f)continue; float d=9; for(int e=head[(int)((z+512)/8)*G+(int)((x+384)/8)];e>=0;e=nx[e]){ const float*o=s+id[e]*7; float a=x-o[0],b=z-o[1],m; if(o[2]>0)m=hypotf(a,b)-o[2]; else m=fmaxf(fabsf(a*o[5]-b*o[6])-o[3],fabsf(a*o[6]+b*o[5])-o[4]); if(m<d)d=m; } if(d<.08f)continue;
    float a=ns(x*.055f,z*.055f,4),b=ns(x*.11f,z*.11f,8),u=rf(),S=rr(.40,.62)*(1+.25f*a); int kd=0;
    if(fo<.5f){ if(a>.20f&&u<.13f){kd=3;S=rr(.50,.64);} else if(a<-.24f&&u<.12f){kd=7;S=rr(.52,.70);} else if(b>.20f&&u<.38f){kd=2;S=rr(.42,.60);} else if(u>.965f||(b<-.30f&&a>-.1f&&u>.72f)){kd=1;S=rr(.55,.80);} }
    else { if(b>.05f&&u<.16f){kd=4;S=rr(.75,1.25);} else if(u<.55f){kd=5;S=rr(.48,.76);} else if(b<-.2f&&u<.66f){kd=2;S=rr(.45,.65);} else if(a<-.28f&&u>.9f)kd=7; }
    if(shore){ kd=u<.62f?6:0; if(kd==6)S=rr(.9,1.35); } else if(d<.55f){ S*=1.3f; if(u<.4f)kd=2; } if(pass)S*=1.13f; S*=1-.28f*ss(.02,.3,road+ar);
    float warm=cl(.45f+a*1.4f+rr(-.2,.2),0,1),br=rr(.80,1.12); if(n>=max)return n; int cx=(int)((x+384)/16),cz=(int)((z+512)/16); cellof[n]=cz*48+cx; uint8_t*p=out+n*8; p[0]=(x+384-cx*16)/16*255; p[1]=(z+512-cz*16)/16*255; p[2]=rf()*255; p[3]=cl(S/1.7f,0,1)*255; p[4]=rr(0,1)*255; p[5]=kd|(fo>.5f?8:0); p[6]=(br-.7f)/.5f*255; p[7]=warm*255; n++; } }
  return n; }
