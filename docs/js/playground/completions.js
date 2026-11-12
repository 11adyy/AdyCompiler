import { aplHeaders, aplKeywords, aplTypes, aplConstants, aplStdlibFunctions, aplAnnotations, createSnippets } from './completion-data.js';

export function registerCompletions(monaco) {
  const aplSnippets = createSnippets(monaco);
  function completionRange(model, position) {
    const word = model.getWordUntilPosition(position);
    return {
      startLineNumber: position.lineNumber,
      endLineNumber: position.lineNumber,
      startColumn: word.startColumn,
      endColumn: word.endColumn
    };
  }

  function withCommonCompletionFields(item, range, sortPrefix) {
    const insertText = item.insertText || '';
    const usesSnippetPlaceholders = /\$\{?\d/.test(insertText);
    return {
      ...item,
      range,
      sortText: sortPrefix + item.label,
      insertTextRules: item.kind === monaco.languages.CompletionItemKind.Snippet || usesSnippetPlaceholders
        ? monaco.languages.CompletionItemInsertTextRule.InsertAsSnippet
        : item.insertTextRules
    };
  }

  monaco.languages.registerCompletionItemProvider('apl', {
    triggerCharacters: ['#', '<', '"', '@', '[', '.', ':'],
    provideCompletionItems: function(model, position) {
      const line = model.getLineContent(position.lineNumber);
      const prefix = line.slice(0, position.column - 1);
      const includeMatch = prefix.match(/^\s*#\s*include\s*([<"])([^>"]*)$/);

      if (includeMatch) {
        const closer = includeMatch[1] === '<' ? '>' : '"';
        const typed = includeMatch[2] || '';
        const range = {
          startLineNumber: position.lineNumber,
          endLineNumber: position.lineNumber,
          startColumn: position.column - typed.length,
          endColumn: position.column
        };

        return {
          suggestions: aplHeaders.map(header => ({
            label: header,
            kind: monaco.languages.CompletionItemKind.Module,
            detail: 'CCClib header',
            documentation: '#include <' + header + '>',
            insertText: header + closer,
            range,
            sortText: '0' + header
          }))
        };
      }

      const annotationMatch = prefix.match(/(@\[?[A-Za-z_]*)$/);
      if (annotationMatch) {
        const range = {
          startLineNumber: position.lineNumber,
          endLineNumber: position.lineNumber,
          startColumn: position.column - annotationMatch[1].length,
          endColumn: position.column
        };

        return {
          suggestions: aplAnnotations.map(item => withCommonCompletionFields({
            ...item,
            kind: monaco.languages.CompletionItemKind.Property
          }, range, '0'))
        };
      }

      const range = completionRange(model, position);
      const suggestions = [
        ...aplSnippets.map(item => withCommonCompletionFields(item, range, '0')),
        ...aplAnnotations.map(item => withCommonCompletionFields({
          ...item,
          kind: monaco.languages.CompletionItemKind.Property
        }, range, '1')),
        ...aplKeywords.map(label => ({
          label,
          kind: monaco.languages.CompletionItemKind.Keyword,
          insertText: label,
          detail: 'APL keyword',
          range,
          sortText: '2' + label
        })),
        ...aplTypes.map(label => ({
          label,
          kind: monaco.languages.CompletionItemKind.TypeParameter,
          insertText: label,
          detail: 'APL type',
          range,
          sortText: '3' + label
        })),
        ...aplStdlibFunctions.map(item => withCommonCompletionFields({
          ...item,
          kind: monaco.languages.CompletionItemKind.Function
        }, range, '4')),
        ...aplConstants.map(label => ({
          label,
          kind: monaco.languages.CompletionItemKind.Constant,
          insertText: label,
          detail: 'CCClib constant',
          range,
          sortText: '5' + label
        })),
        ...aplHeaders.map(header => ({
          label: '#include <' + header + '>',
          kind: monaco.languages.CompletionItemKind.Module,
          insertText: '#include <' + header + '>',
          detail: 'CCClib header',
          range,
          sortText: '6' + header
        }))
      ];

      return { suggestions };
    }
  });

}
