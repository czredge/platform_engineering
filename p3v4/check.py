import os, ssl, sys, urllib.request
ctx = ssl.create_default_context(cafile=os.path.expanduser("~/pki/ca.crt"))
try:
    print(urllib.request.urlopen("https://hello.lab.example", context=ctx).read().decode().strip())
except Exception as e:
    print(e)
