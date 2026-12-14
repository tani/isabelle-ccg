'use strict';
const el = id => document.getElementById(id);
const form = el('controls');
const examples = [
  ['Type raising', 'TB', 'S/NP', 'Alice : NP\nlikes : (S\\NP)/NP'],
  ['Application', 'T', 'S', 'Alice : NP\nlikes : (S\\NP)/NP\ntea : NP'],
  ['Harmonic', 'TB', 'S/NP', 'will : S/VP\nread : VP/NP'],
  ['Crossed', 'TBX', 'X', 'a : Y/Z\nb : X\\Y\nc : Z'],
  ['Repeated raising', 'T', 'S', 'needs : S/(U/(U\\(T/(T\\N))))\nn : N'],
  ['Ambiguity', 'T', 'S', 'Time : N | NP\nflies : N | S\\NP'],
  ['Rejection', 'TB', 'X\\Z', 'a : X/Y\nb : Y\\Z']
];
const hints = {
  T:'Application and unrestricted type raising.',
  TB:'Application, type raising and harmonic composition.',
  TBX:'All eight rules, including crossed composition.'
};
const rules = {
  Lex:'Lexical assignment', '>T':'Forward type raising', '<T':'Backward type raising',
  '>':'Forward application', '<':'Backward application',
  '>B':'Forward harmonic composition', '<B':'Backward harmonic composition',
  '>B×':'Forward crossed composition', '<B×':'Backward crossed composition'
};
let job, timer;
const svgNS = 'http://www.w3.org/2000/svg';
function element(parent, tag, attrs, text) {
  const e = document.createElementNS(svgNS, tag);
  for (const [key, value] of Object.entries(attrs)) e.setAttribute(key, value);
  if (text !== undefined) e.textContent = text;
  parent.append(e);
  return e;
}
function detail(title, message) {
  const titleNode = document.createElement('strong');
  titleNode.textContent = title;
  el('detail').replaceChildren(titleNode, document.createTextNode(message));
}
// Each subtree reserves a contiguous span. Its rule goes below both premises.
function draw(tree) {
  const ctx = document.createElement('canvas').getContext('2d');
  const math = 'Georgia, "Times New Roman", serif';
  const gap = 34;
  function measure(t) {
    const children = t.children.map(measure);
    ctx.font = 'italic 24px ' + math;
    let width = Math.ceil(ctx.measureText(t.cat).width) + 38;
    ctx.font = '600 18px system-ui';
    if (t.word) width = Math.max(width, ctx.measureText(t.word).width + 34);
    const inner = children.reduce((v,c) => v+c.width,0) + gap * Math.max(0,children.length-1);
    const y = children.length ? Math.max(...children.map(c => c.y))+72 : 74;
    return {t,children,inner,width: Math.max(width,inner,100),y};
  }
  const layout = measure(tree);
  const w = Math.ceil(layout.width)+88, h = layout.y+32;
  const svg = element(el('canvas'),'svg',{width:w,height:h,viewBox:'0 0 '+w+' '+h,
    'font-family':math,'text-anchor':'middle','aria-label':'CCG derivation of '+tree.cat});
  let selected;
  function paint({t,children,inner,width,y}, x) {
    let start = x+(width-inner)/2;
    for (const c of children) {paint(c,start); start += c.width+gap;}
    const center = x+width/2;
    const group = element(svg,'g',{role:'button',tabindex:'0',cursor:'pointer',
      'aria-label':rules[t.rule]+' yielding '+t.cat});
    const top = y-34;
    const label = children.length ? t.rule : '';
    const sentence = (t.word || t.children.map(c=>c.cat).join('    ·    '))+'   ⟹   '+t.cat;
    element(group,'title',{},rules[t.rule]+' — '+sentence);
    element(group,'rect',{x,y:y-63,width:width+26,height:74,fill:'transparent'});
    if (t.word) element(group,'text',{x:center,y:top-12,fill:'#143d3b','font-family':'system-ui',
      'font-weight':600,'font-size':18},t.word);
    const line = element(group,'line',{x1:x+4,x2:x+width-4,y1:top,y2:top,
      stroke:'#234340','stroke-width':t.word?1:1.6});
    if (label) element(group,'text',{x:x+width+1,y:top+5,'text-anchor':'start',
      fill:'#006f5a','font-size':16,'font-weight':700},label);
    element(group,'text',{x:center,y,fill:'#142f30','font-style':'italic','font-size':24},t.cat);
    function select() {
      if (selected) selected.setAttribute('stroke','#234340');
      selected = line;
      line.setAttribute('stroke','#cc5827');
      detail(rules[t.rule]+'  '+label,sentence);
    }
    group.onclick = select;
    group.onkeydown = e => { if (e.key==='Enter'||e.key===' ') {e.preventDefault();select();} };
  }
  paint(layout,29);
  // Keep short proofs legible on phones. Wide trees retain scrollable, uncut spans.
  const available = el('canvas').parentElement.clientWidth-34;
  const scale = Math.min(1.22,Math.max(0.75,available/w));
  svg.style.width = w*scale+'px';
  svg.style.height = h*scale+'px';
  el('save').disabled = false;
}
function state(key, label) {
  el('status').dataset.state = key;
  el('status').textContent = label;
}
function stop() {
  clearTimeout(timer);
  if (job) job.terminate();
  job = null;
  el('run').innerHTML = 'Parse <span aria-hidden="true">→</span>';
}
function reset() {
  stop();
  el('save').disabled = true;
  el('canvas').replaceChildren();
  el('modeHint').textContent = hints[form.elements.mode.value];
}
function message(text) {
  const p = document.createElement('p');
  p.textContent = text;
  el('canvas').replaceChildren(p);
}
function finish({status,tree,message:info}) {
  stop();
  el('canvas').replaceChildren();
  if (status==='accepted') {
    state(status,'Derived');
    draw(tree);
    detail('Checked derivation · '+form.elements.mode.value, 'Select a line to inspect its rule and premises.');
  } else if (status==='rejected') {
    state(status,'Rejected');
    message('No derivation in '+form.elements.mode.value+' yields '+el('goal').value+'.');
    detail('Search complete','Change the calculus, lexical entries or goal and parse again.');
  } else {
    state(status,status==='invalid'?'Invalid input':'Incomplete');
    message(info);
    detail('No verdict','Check the entries or try a smaller example.');
  }
}
function run() {
  reset();
  state('running','Searching');
  message('Looking for a derivation…');
  detail('Search in progress','Exhaustive TBX search can take a long time. You can stop at any point.');
  el('run').textContent = 'Stop search';
  const worker = job = new Worker('worker.js');
  worker.onmessage = e => { if (worker===job) finish(e.data); };
  worker.onerror = () => { if (worker===job) finish({status:'incomplete',message:'Could not run the parser. Please reload.'}); };
  timer = setTimeout(() => finish({status:'incomplete',message:'Search stopped after 15 seconds. Derivability remains open.'}),15000);
  worker.postMessage({mode:form.elements.mode.value,goal:el('goal').value,input:el('input').value});
}
form.onsubmit = e => {
  e.preventDefault();
  if (job) finish({status:'incomplete',message:'Search stopped by the reader.'});
  else run();
};
form.oninput = () => {
  reset();
  for (const b of el('presets').children) b.setAttribute('aria-pressed','false');
  state('ready','Ready');
  message('Parse to see the new derivation.');
  detail('Input changed','The previous result has been cleared.');
};
el('save').onclick = () => {
  const figure = el('canvas').querySelector('svg').cloneNode(true);
  figure.removeAttribute('style');
  const url = URL.createObjectURL(new Blob([new XMLSerializer().serializeToString(figure)],{type:'image/svg+xml'}));
  const a = document.createElement('a');
  a.href = url;
  a.download = 'derivation.svg';
  a.click();
  setTimeout(()=> URL.revokeObjectURL(url),1000);
};
for (const [label,mode,goal,input] of examples) {
  const b = document.createElement('button');
  b.textContent = label;
  b.onclick = () => {
    for (const item of el('presets').children) item.setAttribute('aria-pressed',String(item===b));
    form.elements.mode.value = mode;
    el('goal').value = goal;
    el('input').value = input;
    run();
  };
  el('presets').append(b);
}
el('presets').firstChild.click();
