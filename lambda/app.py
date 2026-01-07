import json
import base64
import boto3

rekognition = boto3.client("rekognition")

def cors():
    return {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type"
    }

def lambda_handler(event, context):

    if event["requestContext"]["http"]["method"] == "OPTIONS":
        return {"statusCode": 200, "headers": cors(), "body": ""}

    body = json.loads(event["body"])
    feature = body.get("feature")

    image = {"Bytes": base64.b64decode(body["image"])}

    if feature == "labels":
        result = rekognition.detect_labels(Image=image, MaxLabels=10)

    elif feature == "face_analysis":
        result = rekognition.detect_faces(Image=image, Attributes=["ALL"])

    elif feature == "celebrity":
        result = rekognition.recognize_celebrities(Image=image)

    elif feature == "text":
        result = rekognition.detect_text(Image=image)

    elif feature == "ppe":
        result = rekognition.detect_protective_equipment(
            Image=image,
            SummarizationAttributes={
                "MinConfidence": 80,
                "RequiredEquipmentTypes": ["FACE_COVER", "HEAD_COVER", "HAND_COVER"]
            }
        )

    elif feature == "face_compare":
        source = {"Bytes": base64.b64decode(body["image"])}
        target = {"Bytes": base64.b64decode(body["image2"])}

        result = rekognition.compare_faces(
            SourceImage=source,
            TargetImage=target,
            SimilarityThreshold=80
        )

    else:
        return {"statusCode": 400, "headers": cors(), "body": "Invalid feature"}

    return {
        "statusCode": 200,
        "headers": cors(),
        "body": json.dumps(result)
    }
