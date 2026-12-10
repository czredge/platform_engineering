# reviews: built on the shop's base image (same Python, same libraries, same telemetry), so it's patched together with the shop.
FROM localhost:5000/shop@sha256:870537bdbe2ec06529b520b9886747ac78163cfb04364dc622951683463502f9
COPY telemetry.py reviews.py test_reviews.py /app/
ENV SERVICE_NAME=reviews
CMD ["/venv/bin/python", "reviews.py"]
