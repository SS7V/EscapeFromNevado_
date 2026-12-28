/**
 * Uses DOMPurify to purify/sanitise HTML.
 */

import DOMPurify from 'dompurify';

// Default values
let defTag = [
  'b',
  'br',
  'center',
  'code',
  'dd',
  'del',
  'div',
  'dl',
  'dt',
  'em',
  'font',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'hr',
  'i',
  'ins',
  'li',
  'menu',
  'ol',
  'p',
  'pre',
  'span',
  'strong',
  'table',
  'tbody',
  'td',
  'th',
  'thead',
  'tfoot',
  'tr',
  'u',
  'ul',
];
let defAttr = ['class', 'style', 'background'];

export const escapeHtml = input => {
  const text = document.createElement('span');
  text.textContent = input;
  return text.innerHTML;
};

/**
 * Feed it a string and it should spit out a sanitized version.
 *
 * @param {string} input
 * @param {array} tags
 * @param {array} forbidAttr
 */
export const sanitizeText = (input, tags = defTag, forbidAttr = defAttr) => {
  if (!DOMPurify.isSupported) {
    return escapeHtml(input);
  }
  // This is VERY important to think first if you NEED
  // the tag you put in here.  We are pushing all this
  // though dangerouslySetInnerHTML and even though
  // the default DOMPurify kills javascript, it dosn't
  // kill href links or such
  return DOMPurify.sanitize(input, {
    ALLOWED_TAGS: tags,
    FORBID_ATTR: forbidAttr,
  });
};

const paperTags = [...defTag, 'big', 'input', 's', 'small', 'sub', 'sup', 'tt'];
const paperAttributes = [
  'align', 'border', 'cellpadding', 'cellspacing', 'color', 'colspan',
  'disabled', 'face', 'id', 'maxlength', 'rowspan', 'size', 'style', 'value',
];
const paperStyles = [
  'background-color', 'color', 'font-family', 'font-size', 'font-style',
  'font-weight', 'max-width', 'min-width', 'text-align', 'text-decoration',
];
const paperStyleValue = /^(?:[\w\s#.,'%-]+|rgba?\([\d.,%\s]+\))$/i;

export const sanitizePaperHtml = (html, readOnly) => {
  if (!DOMPurify.isSupported) {
    return escapeHtml(html);
  }
  const paper = DOMPurify.sanitize(html, {
    ALLOWED_TAGS: paperTags,
    ALLOWED_ATTR: paperAttributes,
    ALLOW_ARIA_ATTR: false,
    ALLOW_DATA_ATTR: false,
    RETURN_DOM: true,
  });
  for (const element of Array.from(paper.querySelectorAll('[style]'))) {
    const styles = paperStyles.map(
      name => element.style.getPropertyValue(name));
    element.removeAttribute('style');
    paperStyles.forEach((name, index) => {
      if (paperStyleValue.test(styles[index])) {
        element.style.setProperty(name, styles[index]);
      }
    });
  }
  for (const element of Array.from(paper.querySelectorAll('[id]:not(input)'))) {
    element.removeAttribute('id');
  }
  for (const field of Array.from(paper.querySelectorAll('input'))) {
    if (!/^paperfield_\d+$/.test(field.id)) {
      field.parentNode.removeChild(field);
      continue;
    }
    field.type = 'text';
    field.disabled = readOnly || field.disabled;
  }
  return paper.innerHTML;
};
