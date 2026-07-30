from ai.local import LocalAIProvider

from compiler.ai_compiler import AICompiler

from compiler.ai_runner import AIRunner


code = """
Say "Hello from Mink"

Set score to 10

Add 5 to score

Say score
"""


provider = LocalAIProvider(
    url="http://127.0.0.1:8080/v1/chat/completions",
    model="local-model"
)


compiler = AICompiler(
    provider
)


runner = AIRunner(
    compiler
)


runner.run(
    code
)
