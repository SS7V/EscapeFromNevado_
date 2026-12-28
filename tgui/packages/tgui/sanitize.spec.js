import { sanitizePaperHtml } from './sanitize';

const renderPaper = (html, readOnly = false) => {
  const paper = document.createElement('div');
  paper.innerHTML = sanitizePaperHtml(html, readOnly);
  return paper;
};

test('paper keeps formatting and filters links and other unsupported markup', () => {
  const paper = renderPaper(
    '<h2 id="paper-title" data-label="header">Form</h2>'
    + '<b style="color: red; position: fixed">Supervisor</b>'
    + '<a href="/reference">Reference</a><button>OK</button>');

  expect(paper.querySelector('h2').outerHTML).toBe('<h2>Form</h2>');
  expect(paper.querySelector('b').style.color).toBe('red');
  expect(paper.querySelector('b').style.position).toBe('');
  expect(paper.querySelector('a, button')).toBeNull();
  expect(paper.textContent).toBe('FormSupervisorReferenceOK');
});

test('paper keeps valid form fields and makes them read-only for readers', () => {
  const html = '[<input id="paperfield_1" maxlength="24" size="24" />]'
    + '[<input id="paperfield_2" value="Jane" disabled />]'
    + '<input id="unrelated" />';
  const editing = renderPaper(html);
  const reading = renderPaper(html, true);

  expect(editing.querySelectorAll('input')).toHaveLength(2);
  expect(editing.querySelector('#paperfield_1').maxLength).toBe(24);
  expect(editing.querySelector('#paperfield_1').disabled).toBe(false);
  expect(editing.querySelector('#paperfield_2').disabled).toBe(true);
  expect(reading.querySelector('#paperfield_1').disabled).toBe(true);
  expect(reading.querySelector('#paperfield_2').value).toBe('Jane');
});
