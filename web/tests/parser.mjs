import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';

const context = vm.createContext({console});
vm.runInContext(readFileSync('build/site/parser.js', 'utf8'), context);
function parse(mode,goal,input){
  const args = JSON.stringify([mode,goal,input]);
  return vm.runInContext('parseCCG(...'+args+')',context,{timeout:5000});
}
function witness(mode,goal,input,rule) {
  const result = parse(mode,goal,input);
  assert.equal(result.status,'accepted',input);
  assert.equal(result.tree.cat,goal);
  assert.equal(result.tree.rule,rule);
  function leaves(t) {return t.word ? [t.word] : Array.from(t.children).flatMap(leaves);}
  assert.deepEqual(leaves(result.tree),input.split('\n').map(line=>line.split(':')[0]));
  return result.tree;
}
witness('T','X','a:X/Y\nb:Y','>');
witness('T','X','a:Y\nb:X\\Y','<');
witness('T','X/(X\\Y)','a:Y','>T');
witness('T','X\\(X/Y)','a:Y','<T');
witness('TB','X/Z','a:X/Y\nb:Y/Z','>B');
witness('TB','X\\Z','a:Y\\Z\nb:X\\Y','<B');
witness('TBX','X\\Z','a:X/Y\nb:Y\\Z','>B×');
witness('TBX','X/Z','a:Y/Z\nb:X\\Y','<B×');
const t = witness('T','S','f:S/(U/(U\\(T/(T\\N))))\nx:N','>');
assert.equal(t.children[1].rule,'>T');
assert.equal(t.children[1].children[0].rule,'>T');
assert.equal(witness('T','S','x:N | NP\nv:S\\NP','<').children[0].cat,'NP');
assert.equal(parse('TB','X\\Z','a:X/Y\nb:Y\\Z').status,'rejected');
assert.equal(parse('T','X/Z','a:X/Y\nb:Y/Z').status,'rejected');
assert.equal(parse('T','S','a:X/Y/Z').status,'invalid');
assert.equal(parse('TBX','S','x:NP\nv:S\\NP\ny:X').status,'rejected');
console.log('Scala.js passed all eight rules, lexical order, ambiguity, repeated raising and negative tests.');
