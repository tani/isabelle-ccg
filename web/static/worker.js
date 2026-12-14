// A slow exhaustive search is isolated so the reader can interrupt it.
importScripts('parser.js');
self.onmessage = ({data: {mode, goal, input}}) => {
  try {
    self.postMessage(parseCCG(mode, goal, input));
  } catch (error) {
    self.postMessage({status: 'incomplete', message: 'The computation exceeded browser resources.'});
  }
};
