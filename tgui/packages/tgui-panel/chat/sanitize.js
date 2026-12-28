import createDOMPurify from 'dompurify';

const purifier = createDOMPurify(window);
const forbiddenTags = ['form', 'iframe', 'link', 'style', 'video'];
const liveOptions = {
  USE_PROFILES: { html: true },
  FORBID_TAGS: forbiddenTags,
  RETURN_DOM_FRAGMENT: true,
};
const historyOptions = { ...liveOptions, FORBID_TAGS: [...forbiddenTags, 'a'] };

if (purifier.isSupported) {
  // BYOND uses its own scheme for game links such as the vote button.
  purifier.addHook('uponSanitizeAttribute', (node, attribute) => {
    if (node.nodeName === 'A' && attribute.attrName === 'href'
      && /^byond:\/\/[^\s\u0000-\u001f]*$/i.test(attribute.attrValue)) {
      attribute.forceKeepAttr = true;
    }
  });
}

export const renderChatHtml = (node, html, fromStorage) => {
  if (!purifier.isSupported) {
    node.textContent = html;
    return;
  }
  node.appendChild(purifier.sanitize(html,
    fromStorage ? historyOptions : liveOptions));
};
