// Rendering: materials, sky, water, volumetric fog, bloom and tone mapping. Every effect has a switch in FX.
import * as THREE from 'three';
import { Reflector } from 'three/addons/objects/Reflector.js';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
export { THREE };

export const FX = { noise: 1, normal: 1, rough: 1, ao: 1, shadow: 1, sss: 1, reflect: 1, caustic: 1, rim: 1, fog: 1, bloom: 1, aces: 1 };
const V3 = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z), C = h => new THREE.Color(h);

// ---------- noise ----------
export function rng(seed) { let s = seed >>> 0; return () => ((s = Math.imul(s ^ (s >>> 15), 2246822519) + 0x9e3779b9 | 0, (s ^ (s >>> 13)) >>> 0) / 4294967296); }
const hash = (x, y, p) => { x = ((x % p) + p) % p; y = ((y % p) + p) % p; let h = Math.imul(x, 374761393) + Math.imul(y, 668265263) | 0; h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
export function vnoise(x, y, p = 4096) { const i = Math.floor(x), j = Math.floor(y), f = x - i, g = y - j, u = f * f * f * (f * (f * 6 - 15) + 10), v = g * g * g * (g * (g * 6 - 15) + 10), a = hash(i, j, p), b = hash(i + 1, j, p), c = hash(i, j + 1, p), d = hash(i + 1, j + 1, p); return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v; }
export function fbm(x, y, o = 5, p = 4096) { let s = 0, a = .5; for (let i = 0; i < o; i++) { s += a * vnoise(x, y, p); x = x * 2 + (p < 4096 ? 0 : 17.3); y = y * 2 + (p < 4096 ? 0 : 9.1); p *= 2; a *= .5; } return s; }
export const ridge = (x, y, o = 5) => { let s = 0, a = .5; for (let i = 0; i < o; i++) { const n = 1 - Math.abs(vnoise(x, y) * 2 - 1); s += a * n * n; x = x * 2.03 + 5.1; y = y * 2.03 + 8.7; a *= .5; } return s; };

/** One tiling texture: red+green = surface slope (normal map), blue = roughness, alpha = height. */
function detailMap(kind) {
  const n = 256, h = new Float32Array(n * n), d = new Uint8Array(n * n * 4);
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
    const u = x / n, v = y / n; let q;
    if (kind === 'cloth') q = .5 + .22 * Math.sin(u * Math.PI * 2 * 32) * Math.cos(v * Math.PI * 2 * 32) + .3 * fbm(u * 8, v * 8, 4, 8);
    else { const w = fbm(u * 4, v * 4, 3, 4); q = .62 * fbm(u * 8 + 0, v * 8 + 0, 6, 8) + .38 * Math.abs(fbm(u * 6, v * 6, 5, 6) * 2 - 1) + .12 * w; }
    h[y * n + x] = q;
  }
  const at = (x, y) => h[((y + n) % n) * n + (x + n) % n], k = kind === 'cloth' ? 2.6 : 7;
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const i = (y * n + x) * 4; d[i] = 128 + 127 * Math.max(-1, Math.min(1, (at(x - 1, y) - at(x + 1, y)) * k)); d[i + 1] = 128 + 127 * Math.max(-1, Math.min(1, (at(x, y - 1) - at(x, y + 1)) * k)); d[i + 2] = 255 * Math.min(1, .35 + at(x, y) * .7); d[i + 3] = 255 * Math.min(1, at(x, y)); }
  const t = new THREE.DataTexture(d, n, n); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.magFilter = THREE.LinearFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.generateMipmaps = true; t.anisotropy = 4; t.needsUpdate = true; return t;
}
const ROCK = detailMap('rock'), CLOTH = detailMap('cloth');

export const U = { // shared by every material
  uT: { value: 0 }, uSun: { value: V3(0, 1, 0) }, uSunC: { value: C('#fff') }, uRim: { value: C('#fff') }, uWaterY: { value: -99 }, uCau: { value: C('#fff') }, uCov: { value: C('#fff') }, uCovA: { value: 0 }, uWind: { value: .3 }, uWet: { value: 0 },
  fNoise: { value: 1 }, fNormal: { value: 1 }, fRough: { value: 1 }, fAo: { value: 1 }, fSss: { value: 1 }, fCau: { value: 1 }, fRim: { value: 1 }, tRock: { value: ROCK }, tCloth: { value: CLOTH },
};
const FRAG = `
uniform float uT,uWaterY,uCovA,uWet,fNoise,fNormal,fRough,fAo,fSss,fCau,fRim; uniform vec3 uSun,uSunC,uRim,uCau,uCov; uniform sampler2D tRock,tCloth;
varying vec3 vW,vWN; varying vec4 vP; varying float vAo;
vec4 tri(sampler2D t,vec3 p,vec3 b){return texture2D(t,p.zy)*b.x+texture2D(t,p.xz)*b.y+texture2D(t,p.xy)*b.z;}
vec3 triN(sampler2D t,vec3 p,vec3 b,float k){vec2 x=texture2D(t,p.zy).xy*2.-1.,y=texture2D(t,p.xz).xy*2.-1.,z=texture2D(t,p.xy).xy*2.-1.;return k*(vec3(0.,x.y,x.x)*b.x+vec3(y.x,0.,y.y)*b.y+vec3(z.x,z.y,0.)*b.z);}
float caustic(vec2 u){vec2 p=mod(u*6.2831,6.2831)-250.,i=p;float c=1.,T=uT*.55;for(int n=0;n<4;n++){float t=T*(1.-3.5/float(n+1));i=p+vec2(cos(t-i.x)+sin(t+i.y),sin(t-i.y)+cos(t+i.x));c+=1./length(vec2(p.x/(sin(i.x+t)/.005),p.y/(cos(i.y+t)/.005)));}c/=4.;c=1.17-pow(c,1.4);return pow(abs(c),8.);}
`;
/** Adds the shared looks to a three.js material. o: kind (0 land, 1 character), scale, bump, cover (snow/sand on top), wind */
export function enhance(m, o = {}) {
  const { scale = .22, bump = .8, kind = 0, cover = 0, wind = 0, sss = 0, leaf = 0 } = o;
  m.onBeforeCompile = s => {
    Object.assign(s.uniforms, U);
    s.vertexShader = s.vertexShader.replace('#include <common>', `#include <common>
      uniform float uT,uWind; varying vec3 vW,vWN; varying vec4 vP; varying float vAo; ${kind ? 'attribute vec4 props; attribute vec4 tint;' : 'attribute float ao;'}`)
      .replace('#include <begin_vertex>', `#include <begin_vertex>
      ${kind ? `vP=props;vAo=tint.a; float sway=smoothstep(.15,1.,1.-abs(uv.y-.35))*uv.x; transformed.x+=sin(uT*1.6+position.y*2.5+position.z*3.)*.012*sway; transformed.z+=cos(uT*1.3+position.y*3.)*.010*sway; transformed.y+=sin(uT*1.7)*.004*smoothstep(.45,.8,uv.y);`
        : `vP=vec4(roughness_,0.,0.,${sss.toFixed(2)});vAo=ao;`}
      ${wind ? `{vec4 wp=vec4(transformed,1.);
        #ifdef USE_INSTANCING
        wp=instanceMatrix*wp;
        #endif
        wp=modelMatrix*wp; float g=sin(uT*1.4+wp.x*.35+wp.z*.27)+.5*sin(uT*3.1+wp.x*1.3+wp.y); transformed.xz+=g*uWind*${wind.toFixed(3)};}` : ''}`.replace('roughness_', '1.'))
      .replace('#include <project_vertex>', `#include <project_vertex>
      {vec4 wp=vec4(transformed,1.);vec3 wn=objectNormal;
      #ifdef USE_INSTANCING
      wp=instanceMatrix*wp;wn=mat3(instanceMatrix)*wn;
      #endif
      vW=(modelMatrix*wp).xyz;vWN=normalize(mat3(modelMatrix)*wn);}`);
    s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\n' + FRAG)
      .replace('#include <color_fragment>', `#include <color_fragment>
      vec3 wn0=normalize(vWN); vec3 bl=pow(abs(wn0),vec3(4.));bl/=bl.x+bl.y+bl.z;
      ${kind ? 'vec4 dt=tri(tCloth,vW*2.6,bl);' : leaf ? 'vec4 dt=vec4(.5,.5,.5,.5);' : `vec4 dt=tri(tRock,vW*${scale.toFixed(3)},bl);vec4 dl=tri(tRock,vW*${(scale * .17).toFixed(3)},bl);`}
      ${kind || leaf ? '' : 'diffuseColor.rgb*=mix(1.,(.62+.75*dt.a)*(.70+.62*dl.a),fNoise);'}
      ${cover ? `float cv=smoothstep(.42,.72,wn0.y+(dt.a-.5)*.6*fNoise)*uCovA; diffuseColor.rgb=mix(diffuseColor.rgb,uCov*(.88+.2*dt.a),cv);` : 'float cv=0.;'}
      ${kind ? '' : 'float wet=smoothstep(uWaterY+.55,uWaterY+.05,vW.y);diffuseColor.rgb*=1.-.45*wet*(1.-cv);'}`)
      .replace('#include <roughnessmap_fragment>', kind ? 'float roughnessFactor=clamp(vP.x+(dt.b-.6)*.35*fRough,.06,1.);roughnessFactor=mix(.75,roughnessFactor,fRough);'
        : `float roughnessFactor=mix(.95,clamp(roughness*(.45+.75*dt.b)-.35*uWet,.05,1.),fRough);roughnessFactor=mix(roughnessFactor,.72,cv*.6);roughnessFactor=mix(roughnessFactor,.22,wet*.7*fRough);`)
      .replace('#include <metalnessmap_fragment>', kind ? 'float metalnessFactor=vP.y;' : 'float metalnessFactor=metalness;')
      .replace('#include <normal_fragment_maps>', leaf ? '' : `{vec3 dn=${kind ? 'triN(tCloth,vW*2.6,bl,.20)*(1.-min(vP.w*1.2,.94))*(1.-vP.z)' : `(triN(tRock,vW*${scale.toFixed(3)},bl,1.)+.6*triN(tRock,vW*${(scale * 3.7).toFixed(3)},bl,1.))*${bump.toFixed(2)}*(1.-.65*cv)`};
        vec3 wn=normalize(wn0+dn*fNormal); normal=normalize((viewMatrix*vec4(wn,0.)).xyz)*(gl_FrontFacing?1.:${kind ? '1.' : '-1.'});}`)
      .replace('#include <aomap_fragment>', `{float a=mix(1.,vAo${kind || leaf ? '' : '*(.55+.6*dt.a)'},fAo);a=clamp(a,0.,1.);reflectedLight.indirectDiffuse*=a;reflectedLight.indirectSpecular*=a;reflectedLight.directDiffuse*=mix(1.,a,.45);}`)
      .replace('#include <emissivemap_fragment>', `#include <emissivemap_fragment>
      ${kind ? 'totalEmissiveRadiance+=diffuseColor.rgb*vP.z*vP.z*(3.2+.6*sin(uT*2.3+vW.y*2.));' : ''}`)
      .replace('#include <opaque_fragment>', `{vec3 Vw=normalize(cameraPosition-vW);vec3 Nw=normalize(vWN)*(gl_FrontFacing?1.:${kind ? '1.' : '-1.'}); float nl=dot(Nw,uSun);
        float thin=pow(clamp(dot(Vw,-normalize(uSun+Nw*.35)),0.,1.),3.)*1.4+.30*(smoothstep(-.65,.5,nl)-clamp(nl,0.,1.));
        vec3 warm=mix(diffuseColor.rgb,diffuseColor.rgb*vec3(1.5,.75,.6),${kind ? '.6' : '.0'});
        outgoingLight+=warm*uSunC*thin*vP.w*fSss*${kind ? '.55' : '.9'};
        float fr=pow(1.-clamp(dot(Nw,Vw),0.,1.),${kind ? '3.2' : '4.5'}); outgoingLight+=uRim*fr*fRim*${kind ? '(.25+.75*clamp(dot(Nw,normalize(vec3(-uSun.x,.6,-uSun.z)))+.35,0.,1.))*(.35+.65*vAo)' : '.10*vAo'};
        ${kind || leaf ? '' : 'if(vW.y<uWaterY+.25){float dp=clamp((uWaterY-vW.y)*.5,0.,1.);float c=caustic(vW.xz*.16+vWN.xz*.05)*.75+.5*caustic(vW.zx*.093+.3);outgoingLight+=uCau*c*fCau*clamp(Nw.y,.15,1.)*smoothstep(.25,-.1,vW.y-uWaterY)*(1.-.45*dp);}'}
      }
      #include <opaque_fragment>`);
  };
  m.customProgramCacheKey = () => JSON.stringify([kind, scale, bump, cover, wind, sss, leaf]);
  return m;
}
export const land = (color, o = {}) => enhance(new THREE.MeshStandardMaterial({ color, roughness: o.r ?? .92, metalness: o.m ?? 0, vertexColors: !!o.vc, emissive: o.em ?? 0, emissiveIntensity: o.ei ?? 1, side: o.two ? THREE.DoubleSide : THREE.FrontSide, flatShading: !!o.flat }), o);
export const withAo = (g, f) => { const p = g.attributes.position, a = new Float32Array(p.count); for (let i = 0; i < p.count; i++) a[i] = f ? f(p.getX(i), p.getY(i), p.getZ(i), i) : 1; g.setAttribute('ao', new THREE.BufferAttribute(a, 1)); return g; };

// ---------- sculpted characters ----------
export const charMat = enhance(new THREE.MeshStandardMaterial({ vertexColors: true }), { kind: 1 }), cache = {};
export function loadChar(name) {
  return cache[name] ??= fetch(`./m/${name}.bin`).then(r => { if (!r.ok) throw Error(name); return r.arrayBuffer(); }).then(b => {
    const d = new DataView(b), n = d.getUint32(4, true), ni = d.getUint32(8, true), big = d.getUint32(12, true), lo = [16, 20, 24].map(o => d.getFloat32(o, true)), sz = d.getFloat32(28, true); let o = 32;
    const q = new Uint16Array(b, o, n * 4); o += n * 8; const nn = new Int8Array(b, o, n * 4); o += n * 4; const cc = new Uint8Array(b, o, n * 4); o += n * 4; const pp = new Uint8Array(b, o, n * 4); o += n * 4; let sk = null; if (b.byteLength - o - ni * (big ? 4 : 2) >= n * 8) { sk = [new Uint8Array(b, o, n * 4), new Uint8Array(b, o + n * 4, n * 4)]; o += n * 8; } const ix = big ? new Uint32Array(b, o, ni) : new Uint16Array(b, o, ni);
    const P = new Float32Array(n * 3), N = new Float32Array(n * 3), K = new Float32Array(n * 3), uv = new Float32Array(n * 2); let H = 0, c = C('#fff');
    for (let i = 0; i < n; i++) { for (let k = 0; k < 3; k++) { P[i * 3 + k] = lo[k] + q[i * 4 + k] / 65535 * sz; N[i * 3 + k] = nn[i * 4 + k] / 127; } H = Math.max(H, P[i * 3 + 1]); c.setRGB(cc[i * 4] / 255, cc[i * 4 + 1] / 255, cc[i * 4 + 2] / 255, THREE.SRGBColorSpace); K.set([c.r, c.g, c.b], i * 3); }
    for (let i = 0; i < n; i++) { const r = Math.hypot(P[i * 3], P[i * 3 + 2]); uv[i * 2] = Math.min(1, Math.max(0, (r - .16) / .35)) * (P[i * 3 + 1] < H * .72 ? 1 : .2) * (P[i * 3 + 1] > .25 ? 1 : 0); uv[i * 2 + 1] = P[i * 3 + 1] / H; }
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.BufferAttribute(N, 3)); g.setAttribute('color', new THREE.BufferAttribute(K, 3)); g.setAttribute('uv', new THREE.BufferAttribute(uv, 2)); g.setAttribute('tint', new THREE.BufferAttribute(cc, 4, true)); g.setAttribute('props', new THREE.BufferAttribute(pp, 4, true)); g.setIndex(new THREE.BufferAttribute(ix, 1)); if (sk) { g.setAttribute('skinIndex', new THREE.BufferAttribute(sk[0], 4)); g.setAttribute('skinWeight', new THREE.BufferAttribute(sk[1], 4, true)); uv.fill(0); } g.computeBoundingSphere(); g.userData.h = H; return g;
  }).catch(e => { delete cache[name]; throw e; });
}
export async function charMesh(name) { const m = new THREE.Mesh(await loadChar(name), charMat); m.castShadow = m.receiveShadow = true; m.userData.keep = true; return m; }

// ---------- sky ----------
export function sky(o) {
  const m = new THREE.ShaderMaterial({ side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { uT: U.uT, a: { value: C(o.top) }, b: { value: C(o.mid) }, c: { value: C(o.low) }, s: U.uSun, sc: { value: C(o.sun) }, st: { value: o.stars || 0 }, cl: { value: o.clouds ?? .5 }, cc: { value: C(o.cloud || o.mid) }, au: { value: o.aurora || 0 }, disc: { value: o.disc ?? 1 } },
    vertexShader: 'varying vec3 d;void main(){d=position;gl_Position=(projectionMatrix*mat4(mat3(modelViewMatrix))*vec4(position,1.)).xyww;}',
    fragmentShader: `varying vec3 d;uniform vec3 a,b,c,s,sc,cc;uniform float uT,st,cl,au,disc;
    float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);} float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);} float F(vec2 p){float s=0.,a=.5;for(int i=0;i<5;i++){s+=a*n(p);p=p*2.03+7.1;a*=.5;}return s;}
    void main(){vec3 v=normalize(d);float y=max(v.y,0.);vec3 k=mix(c,b,smoothstep(0.,.22,y));k=mix(k,a,smoothstep(.15,.85,y));float q=max(dot(v,s),0.);k+=sc*(pow(q,6.)*.18+pow(q,60.)*.35)*disc+sc*smoothstep(.9992,.9996,q)*6.*disc;
    if(st>0.){vec2 g=v.xz/(abs(v.y)+.25)*70.;vec2 i=floor(g);float r=h(i);float e=length(fract(g)-.5-.3*(vec2(h(i+3.),h(i+7.))-.5));k+=st*step(.93,r)*smoothstep(.10,.0,e)*(.6+.4*sin(uT*2.+r*90.))*smoothstep(.02,.3,v.y)*1.6;}
    if(au>0.){float x=v.x*3.+F(v.xz*2.+uT*.03)*2.;float w=smoothstep(.5,1.,sin(x*2.2+uT*.12)*.5+.5)*smoothstep(.10,.32,v.y)*smoothstep(.85,.35,v.y);k+=au*w*mix(vec3(.1,1.,.6),vec3(.45,.3,1.),smoothstep(.2,.7,v.y))*(.6+.4*n(vec2(x*14.,uT*.4)));}
    vec2 p=v.xz/(v.y+.14)*.9;float f=smoothstep(.62-.32*cl,.98-.2*cl,F(p+uT*.006))*smoothstep(.0,.16,v.y);k=mix(k,mix(cc,sc,.25+.5*pow(q,3.)),f*.75);gl_FragColor=vec4(k,1.);}` });
  const e = new THREE.Mesh(new THREE.SphereGeometry(400, 32, 20), m); e.frustumCulled = false; e.renderOrder = -10; return e;
}
// ---------- water / lava ----------
export function water(o) {
  const g = new THREE.PlaneGeometry(o.size || 260, o.size || 260); let w;
  const uni = { color: { value: null }, tDiffuse: { value: null }, textureMatrix: { value: null }, uT: U.uT, uSun: U.uSun, uSunC: U.uSunC, tN: { value: ROCK }, tH: { value: o.height }, half_: { value: o.half }, wy: { value: o.y }, deep: { value: C(o.deep) }, shal: { value: C(o.shallow) }, sk: { value: C(o.sky) }, fR: { value: 1 }, wave: { value: o.wave ?? 1 }, ice: { value: o.ice || 0 }, foam: { value: o.foam ?? 1 } };
  const shader = { name: 'W', uniforms: uni, vertexShader: 'uniform mat4 textureMatrix;varying vec4 vUv;varying vec3 vW;void main(){vUv=textureMatrix*vec4(position,1.);vW=(modelMatrix*vec4(position,1.)).xyz;gl_Position=projectionMatrix*viewMatrix*vec4(vW,1.);}',
    fragmentShader: `uniform sampler2D tDiffuse,tN,tH;uniform vec3 deep,shal,sk,uSun,uSunC;uniform float uT,half_,wy,fR,wave,ice,foam;varying vec4 vUv;varying vec3 vW;
    void main(){vec2 p=vW.xz;float mv=1.-ice;vec2 n=(texture2D(tN,p*.055+uT*.012*mv).xy+texture2D(tN,p*.13-uT*.017*mv).xy+texture2D(tN,p*.031+vec2(uT*.008*mv,0.)).xy)-1.506; n*=.55*wave;
    vec3 V=normalize(cameraPosition-vW);float dist=length(cameraPosition-vW);vec3 N=normalize(vec3(n.x,1.6,n.y));float g=texture2D(tH,p/(2.*half_)+.5).r;vec2 e=abs(p)/half_;if(max(e.x,e.y)>.98)g=-20.;float dp=max(wy-g,0.);
    float fr=.03+.97*pow(1.-max(dot(N,V),0.),5.);fr=clamp(fr+.10*ice,0.,1.);vec4 u=vUv;u.xy+=n*u.w*.09/(1.+dist*.015);vec3 R=mix(sk,texture2DProj(tDiffuse,u).rgb,fR);
    vec3 body=mix(shal,deep,1.-exp(-dp*.55));float al=1.-exp(-dp*.9);
    if(ice>0.){float cr=texture2D(tN,p*.05).a;float l=smoothstep(.035,.0,abs(cr-.55))+.6*smoothstep(.02,0.,abs(texture2D(tN,p*.12+.4).a-.5));body=mix(body,vec3(.75,.9,1.),l*.35);al=mix(al,1.,.75);}
    vec3 c=mix(body,R,fr*.92+.06);vec3 H=normalize(uSun+V);c+=uSunC*pow(max(dot(N,H),0.),420.)*5.*(1.-ice*.6);
    float fm=smoothstep(.34,.0,dp-.12*sin(uT*1.1+p.x*.6+p.y*.4)-.10)*smoothstep(.30,.62,texture2D(tN,p*.16+uT*.02).a+.22*smoothstep(.2,.0,dp))*foam;c=mix(c,vec3(.95)*(.35+.65*uSunC),fm*.85);
    gl_FragColor=vec4(c,clamp(max(al,fr)+fm,.0,1.));}` };
  w = new Reflector(g, { textureWidth: 512, textureHeight: 512, clipBias: .02, multisample: 0, shader }); w.rotation.x = -Math.PI / 2; w.position.y = o.y; w.material.transparent = true; w.material.depthWrite = false; w.renderOrder = 2;
  // the reflector clones its uniforms; point the live ones back at the shared values
  for (const k of ['uT', 'uSun', 'uSunC']) w.material.uniforms[k] = U[k]; w.material.uniforms.tN.value = ROCK; w.material.uniforms.tH.value = o.height;
  const render = w.onBeforeRender; w.onBeforeRender = (...a) => { const on = FX.reflect && !w.userData.off; w.material.uniforms.fR.value = on ? 1 : 0; if (on) render.apply(w, a); }; w.userData.dispose = () => w.dispose(); return w;
}
export function lava(y, size = 260) {
  const m = new THREE.ShaderMaterial({ uniforms: { uT: U.uT, tN: { value: ROCK } }, vertexShader: 'varying vec3 vW;void main(){vW=(modelMatrix*vec4(position,1.)).xyz;gl_Position=projectionMatrix*viewMatrix*vec4(vW,1.);}',
    fragmentShader: `uniform float uT;uniform sampler2D tN;varying vec3 vW;void main(){vec2 p=vW.xz*.045;vec2 w=texture2D(tN,p*.6+uT*.004).xy-.5;float a=texture2D(tN,p+w*.35+vec2(uT*.006,uT*.003)).a,b=texture2D(tN,p*2.7-w*.3-uT*.005).a;float k=a*.7+b*.3;float hot=smoothstep(.50,.30,k);vec3 c=mix(vec3(.035,.012,.010),vec3(.95,.10,.008),smoothstep(0.,.5,hot));c=mix(c,vec3(3.0,.95,.13),smoothstep(.45,1.,hot));gl_FragColor=vec4(c*(.9+.12*sin(uT*1.3+k*20.)),1.);}` });
  const e = new THREE.Mesh(new THREE.PlaneGeometry(size, size), m); e.rotation.x = -Math.PI / 2; e.position.y = y; return e;
}
// ---------- drifting things: snow, petals, embers, spores, rain, leaves ----------
export function drift(o) {
  const n = o.n, g = new THREE.InstancedBufferGeometry(); const b = o.shape === 'petal' ? [[-.5, 0, 0], [0, -.5, .12], [.5, 0, 0], [0, .62, .12]] : [[-.5, -.5, 0], [.5, -.5, 0], [.5, .5, 0], [-.5, .5, 0]];
  g.setAttribute('position', new THREE.Float32BufferAttribute(b.flat(), 3)); g.setAttribute('uv', new THREE.Float32BufferAttribute([0, 0, 1, 0, 1, 1, 0, 1], 2)); g.setIndex([0, 1, 2, 0, 2, 3]); const r = rng(9), a = new Float32Array(n * 4); for (let i = 0; i < n * 4; i++) a[i] = r(); g.setAttribute('s', new THREE.InstancedBufferAttribute(a, 4)); g.instanceCount = n;
  const m = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: o.add ? THREE.AdditiveBlending : THREE.NormalBlending, uniforms: { uT: U.uT, col: { value: C(o.color) }, col2: { value: C(o.color2 || o.color) }, box: { value: V3(...(o.box || [44, 16, 44])) }, vel: { value: V3(...o.vel) }, size: { value: o.size }, sw: { value: o.swirl ?? .6 }, pow_: { value: o.power ?? 1 }, spin: { value: o.shape === 'petal' ? 1 : 0 }, rain: { value: o.shape === 'rain' ? 1 : 0 }, c0: { value: V3() } },
    vertexShader: `attribute vec4 s;uniform float uT,size,sw,spin,rain;uniform vec3 box,vel,c0;varying vec2 q;varying float k,l;void main(){vec3 p=s.xyz*box+vel*uT*(.6+.8*s.w);p.x+=sin(uT*(.5+s.w)+s.x*40.)*sw;p.z+=cos(uT*(.4+s.y)+s.z*40.)*sw;p=mod(p-c0+box*.5,box)-box*.5+c0;q=uv;k=s.w;float z=size*(.5+s.w);vec4 v;if(spin>.5){float a=uT*(1.+2.*s.x)+s.y*9.,b=uT*(.7+s.z*2.);vec3 o=position*z;o.xy=mat2(cos(a),sin(a),-sin(a),cos(a))*o.xy;o.yz=mat2(cos(b),sin(b),-sin(b),cos(b))*o.yz;v=viewMatrix*vec4(p+o,1.);l=.65+.35*abs(cos(b));}else{v=viewMatrix*vec4(p,1.);v.xy+=position.xy*z*(rain>.5?vec2(.10,9.):vec2(1.));l=1.;}gl_Position=projectionMatrix*v;}`,
    fragmentShader: 'uniform vec3 col,col2;uniform float pow_,spin,rain;varying vec2 q;varying float k,l;void main(){float a=spin>.5?1.:rain>.5?.28*(1.-abs(q.y*2.-1.)):smoothstep(.5,.05,length(q-.5));gl_FragColor=vec4(mix(col,col2,k)*pow_*l,a);if(a<.01)discard;}' });
  const e = new THREE.Mesh(g, m); e.frustumCulled = false; e.renderOrder = 5; e.userData.follow = m.uniforms.c0.value; return e;
}

// ---------- the final picture ----------
const FogShader = { uniforms: { tDiffuse: { value: null }, tCol: { value: null }, tDepth: { value: null }, iP: { value: new THREE.Matrix4() }, iV: { value: new THREE.Matrix4() }, cam: { value: V3() }, sun: U.uSun, sunC: U.uSunC, uT: U.uT, fc: { value: C('#fff') }, dens: { value: .02 }, base: { value: 0 }, fall: { value: .25 }, far_: { value: .004 }, fF: { value: 1 }, fA: { value: 1 }, px: { value: new THREE.Vector2() }, near: { value: .1 }, farZ: { value: 500 }, vig: { value: .35 } },
  vertexShader: 'varying vec2 vUv;void main(){vUv=uv;gl_Position=vec4(position.xy,0.,1.);}',
  fragmentShader: `varying vec2 vUv;uniform sampler2D tCol,tDepth;uniform mat4 iP,iV;uniform vec3 cam,sun,sunC,fc;uniform float uT,dens,base,fall,far_,fF,fA,near,farZ,vig;uniform vec2 px;
  vec3 vp(vec2 u,float d){vec4 p=iP*vec4(vec3(u,d)*2.-1.,1.);return p.xyz/p.w;}
  float h3(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));} float n3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
  void main(){vec3 c=texture2D(tCol,vUv).rgb;if(!(c.r+c.g+c.b<1e4&&c.r+c.g+c.b>=0.))c=vec3(0.);float d=texture2D(tDepth,vUv).x;vec3 v=vp(vUv,d);float j=fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
  if(fA>.5&&d<.9999&&-v.z<60.){vec3 dx=dFdx(v),dy=dFdy(v);vec3 n=normalize(cross(dx,dy));float R=.55,oc=0.;float rs=R/(-v.z)*.9;for(int i=0;i<9;i++){float a=(float(i)+j)*2.4,r=sqrt((float(i)+.5+j*.5)/9.)*rs;vec2 u=vUv+vec2(cos(a)*r,sin(a)*r/px.y*px.x);vec3 q=vp(u,texture2D(tDepth,u).x)-v;float l=length(q);oc+=max(0.,dot(n,q)/(l+.001)-.12)*smoothstep(R*1.6,.05,l);}c*=clamp(1.-oc/9.*2.1,0.,1.);}
  if(fF>.5){vec3 w=(iV*vec4(v,1.)).xyz;vec3 r=w-cam;float L=min(length(r),140.);r=normalize(r);float st=L/12.,T=1.;vec3 S=vec3(0.);float ph=.35+1.5*pow(max(dot(r,sun),0.),5.);vec3 lit=fc+sunC*ph*.32*length(fc);
   for(int i=0;i<12;i++){float t=(float(i)+j)*st;vec3 p=cam+r*t;float m=dens*exp(-max(p.y-base,0.)*fall)*(.25+1.5*n3(p*vec3(.13,.28,.13)+vec3(uT*.12,0.,uT*.07)))+far_;float e=exp(-m*st);S+=T*(1.-e)*lit;T*=e;}
   if(d>.9999)T=mix(1.,T,.55),S*=.55;c=c*T+S;}
  vec2 q=vUv-.5;c*=1.-vig*dot(q,q)*1.6;gl_FragColor=vec4(c,1.);}` };

export class Stage {
  constructor(canvas) {
    const r = this.r = new THREE.WebGLRenderer({ canvas, antialias: false, powerPreference: 'high-performance' }); r.shadowMap.enabled = true; r.shadowMap.type = THREE.PCFSoftShadowMap; r.toneMapping = THREE.ACESFilmicToneMapping; r.info.autoReset = false;
    this.cam = new THREE.PerspectiveCamera(42, 1, .1, 500); this.scene = new THREE.Scene(); this.pm = new THREE.PMREMGenerator(r);
    this.sun = new THREE.DirectionalLight(0xffffff, 3); this.sun.castShadow = true; this.sun.shadow.mapSize.set(2048, 2048); this.sun.shadow.bias = -.0004; this.sun.shadow.normalBias = .035; this.sun.shadow.radius = 5; this.hemi = new THREE.HemisphereLight(0xffffff, 0x444444, .5);
    this.rt = new THREE.WebGLRenderTarget(4, 4, { type: THREE.HalfFloatType, samples: 4 }); this.rt.depthTexture = new THREE.DepthTexture(4, 4, THREE.UnsignedIntType);
    this.fog = new ShaderPass(FogShader); this.bloom = new UnrealBloomPass(new THREE.Vector2(4, 4), .5, .6, 1); this.comp = new EffectComposer(r); this.comp.addPass(this.fog); this.comp.addPass(this.bloom); this.comp.addPass(new OutputPass());
    Object.assign(this.fog.uniforms, { sun: U.uSun, sunC: U.uSunC, uT: U.uT }); this.fog.uniforms.tCol.value = this.rt.texture; this.fog.uniforms.tDepth.value = this.rt.depthTexture; this.q = Math.min(devicePixelRatio || 1, 2) >= 2 ? 1.5 : Math.min(devicePixelRatio || 1, 1.5); this.ms = 16; this.k = 0;
  }
  size(w, h) { this.w = w; this.h = h; const q = this.q, W = Math.max(2, Math.round(w * q)), H = Math.max(2, Math.round(h * q)); this.r.setPixelRatio(1); this.r.setSize(W, H, false); this.comp.setPixelRatio(1); this.comp.setSize(W, H); this.rt.setSize(W, H); this.cam.aspect = w / h; this.cam.updateProjectionMatrix(); this.fog.uniforms.px.value.set(H, W); }
  /** Swap in a new place. b: {objects, look} */
  set(b) {
    for (const o of [...this.scene.children]) { this.scene.remove(o); o.traverse(x => { if (x.userData.keep) return; x.userData.dispose?.(); if (x.geometry) x.geometry.dispose(); if (x.material) x.material.dispose(); if (x.isInstancedMesh) x.dispose(); }); }
    const L = this.look = b.look; U.uSun.value.set(...L.sunDir).normalize(); U.uSunC.value.set(L.sun).multiplyScalar(Math.min(1.6, L.sunI / 3)); U.uRim.value.set(L.rim).multiplyScalar(L.rimI ?? 1); U.uWaterY.value = L.waterY ?? -99; U.uCau.value.set(L.caustic || '#000'); U.uCov.value.set(L.cover || '#fff'); U.uCovA.value = L.cover ? 1 : 0; U.uWind.value = L.wind ?? .3; U.uWet.value = L.wet || 0;
    this.sun.color.set(L.sun); this.sun.intensity = L.sunI; const f = L.focus || [0, 1, 0], z = L.shadowSize || 16; this.sun.target.position.set(...f); this.sun.position.copy(U.uSun.value).multiplyScalar(60).add(this.sun.target.position); Object.assign(this.sun.shadow.camera, { left: -z, right: z, top: z, bottom: -z, near: 5, far: 130 }); this.sun.shadow.camera.updateProjectionMatrix();
    this.hemi.color.set(L.hemi?.[0] || L.sky.mid); this.hemi.groundColor.set(L.hemi?.[1] || '#333'); this.hemi.intensity = L.hemiI ?? .5; this.scene.add(this.sun, this.sun.target, this.hemi); const s = sky(L.sky); this.scene.add(s);
    const es = new THREE.Scene(); es.add(sky({ ...L.sky, disc: .4, stars: 0 })); this.env?.dispose(); this.env = this.pm.fromScene(es, .03, .1, 1000); this.scene.environment = this.env.texture; this.scene.environmentIntensity = L.envI ?? .8;
    const u = this.fog.uniforms; u.fc.value.set(L.fog.color); u.dens.value = L.fog.dens; u.base.value = L.fog.base ?? 0; u.fall.value = L.fog.fall ?? .3; u.far_.value = L.fog.far ?? .004; this.r.toneMappingExposure = L.exposure ?? 1; this.bl = L.bloom ?? .5; for (const o of b.objects) this.scene.add(o); this.tick = b.tick; this.follow = b.objects.filter(o => o.userData.follow);
  }
  draw(t, dt) {
    U.uT.value = t; for (const [k, v] of [['fNoise', 'noise'], ['fNormal', 'normal'], ['fRough', 'rough'], ['fAo', 'ao'], ['fSss', 'sss'], ['fCau', 'caustic'], ['fRim', 'rim']]) U[k].value = FX[v]; this.sun.castShadow = !!FX.shadow; this.tick?.(t, dt); for (const o of this.follow || []) o.userData.follow.copy(this.cam.position);
    const u = this.fog.uniforms, c = this.cam; c.updateMatrixWorld(); u.iP.value.copy(c.projectionMatrixInverse); u.iV.value.copy(c.matrixWorld); u.cam.value.copy(c.position); u.fF.value = FX.fog; u.fA.value = FX.ao && !this.noAo; this.bloom.enabled = !!FX.bloom; this.bloom.strength = this.bl; this.r.toneMapping = FX.aces ? THREE.ACESFilmicToneMapping : THREE.LinearToneMapping;
    const r = this.r; r.info.reset(); r.setRenderTarget(this.rt); r.clear(); r.render(this.scene, c); r.setRenderTarget(null); this.comp.render(dt);
    // keep it smooth: lower or raise the picture size to suit the phone
    if (dt > 0 && dt < .25) { this.ms += (dt * 1000 - this.ms) * .06; if (++this.k > 50) { this.k = 0; const top = Math.min(devicePixelRatio || 1, this.maxQ || 1.6), n = this.ms > 19.5 && this.q > .6 ? this.q * .85 : this.ms < 14 && this.q < top ? Math.min(top, this.q * 1.08) : this.q; if (n !== this.q && !this.locked) { this.q = n; this.size(this.w, this.h); } } }
  }
}
