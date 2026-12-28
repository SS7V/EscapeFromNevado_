import { renderChatHtml } from './sanitize';

const renderMessage = (html, fromStorage = false) => {
  const node = document.createElement('div');
  renderChatHtml(node, html, fromStorage);
  return node;
};

test('live chat keeps game links, icons and tooltip metadata', () => {
  const node = renderMessage(
    '<a href="byond://winset?command=vote">Vote</a>'
    + '<a href="?src=example">Follow</a>'
    + '<img src="chat-icon.png" alt="Radio">'
    + '<span data-component="Tooltip" data-content="Signal">Radio</span>');

  expect(Array.from(node.querySelectorAll('a'), link => (
    link.getAttribute('href')
  ))).toEqual(['byond://winset?command=vote', '?src=example']);
  expect(node.querySelector('img').getAttribute('src')).toBe('chat-icon.png');
  expect(node.querySelector('[data-component]').dataset.content).toBe('Signal');
});

test('live chat strips embedded content and unknown link schemes', () => {
  const node = renderMessage(
    '<iframe title="Example"></iframe>'
    + '<a href="example-scheme://example">Example</a>');

  expect(node.querySelector('iframe')).toBeNull();
  expect(node.querySelector('a').hasAttribute('href')).toBe(false);
  expect(node.textContent).toBe('Example');
});

test('stored chat keeps the text of links without restoring the anchors', () => {
  const node = renderMessage('<a href="?src=example">Follow</a>', true);

  expect(node.querySelector('a')).toBeNull();
  expect(node.textContent).toBe('Follow');
});
