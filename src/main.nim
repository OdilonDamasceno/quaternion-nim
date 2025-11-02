import opengl/glut
import opengl/glu
import opengl
import strutils
import std/sequtils
import std/math
import std/random
import std/os

type
    Vertex = object
        x: float32
        y: float32
        z: float32
    Face = object
        v: int
        vt: int
        vn: int
    Texture = object
        u: float32
        v: float32
    Quaternion = object
        w: float32
        x: float32
        y: float32
        z: float32
    Color = object
        r: float32
        g: float32
        b: float32

proc `*`(q1: Quaternion, q2: Quaternion): Quaternion =
    result = Quaternion(
        w: q1.w * q2.w - q1.x * q2.x - q1.y * q2.y - q1.z * q2.z,
        x: q1.w * q2.x + q1.x * q2.w + q1.y * q2.z - q1.z * q2.y,
        y: q1.w * q2.y - q1.x * q2.z + q1.y * q2.w + q1.z * q2.x,
        z: q1.w * q2.z + q1.x * q2.y - q1.y * q2.x + q1.z * q2.w,
    )

proc conjugate(q: Quaternion): Quaternion =
    result = Quaternion(
        w: q.w,
        x: -q.x,
        y: -q.y,
        z: -q.z
    )

proc rotateVector(v: Vertex, q: Quaternion): Vertex =
    var p = Quaternion(
        w: 1,
        x: v.x,
        y: v.y,
        z: v.z,
    )
    var qConj = q.conjugate()

    var pRot = q * p * qConj

    result = Vertex(
        x: pRot.x,
        y: pRot.y,
        z: pRot.z,
    )

var vertexes: seq[Vertex]
var faces: seq[seq[Face]]
var normals: seq[Vertex]
var textureCoordinates: seq[Texture]

proc readObjFile() =
    let objFile = readFile("./assets/cube.obj")
    for line in objFile.split("\n"):
        var splitLine = line.split(" ")
        var word = splitLine[0]

        splitLine.delete(0)
        if word == "v":
            var vertex: Vertex = Vertex(
                x: parseFloat(splitLine[0]),
                y: parseFloat(splitLine[1]),
                z: parseFloat(splitLine[2])
            )
            vertexes.add(vertex)
        if word == "f":
            var fList: seq[Face]
            for sFace in splitLine:
                var face: Face = Face()
                var splitFace = toSeq(sFace.split("/"))

                face.v = parseInt(splitFace[0])
                face.vt = parseInt(splitFace[1])
                face.vn = parseInt(splitFace[2])

                fList.add(face)
            faces.add(fList)
        if word == "vn":
            var vertex: Vertex = Vertex(
                x: parseFloat(splitLine[0]),
                y: parseFloat(splitLine[1]),
                z: parseFloat(splitLine[2])
            )
            normals.add(vertex)
        if word == "vt":
            var texture: Texture = Texture(
                u: parseFloat(splitLine[0]),
                v: parseFloat(splitLine[1])
            )
            textureCoordinates.add(texture)


var radian: float = 1.0

randomize()

var colors: seq[Color]

for index in 0..10:
    colors.add(Color(
        r: rand(1.0),
        g: rand(1.0),
        b: rand(1.0)
    ))


proc display() {.cdecl.} =
    glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT)

    radian += 0.5
    var angle = radian * PI / 180

    glLoadIdentity();
    gluLookAt(0, 0, 0, -0.1, -0.1, -0.1, 1, 0, 1);

    var faceNum = 0
    for face in faces:
        glBegin(GL_LINE_LOOP)
        var color = colors[faceNum]
        glColor3f(color.r, color.g, color.b)
        echo "------------- Face -------------"
        for f in face:
            var v: int = f.v - 1
            var vt: int = f.vt - 1
            var vn: int = f.vn - 1

            var vertex = vertexes[v]
            var axis = Vertex(x: 0, y: 1, z: 0)

            var q = Quaternion(
                w: cos(angle / 2),
                x: axis.x * sin(angle / 2),
                y: axis.y * sin(angle / 2),
                z: axis.z * sin(angle / 2),
            )

            var rVert = vertex.rotateVector(q)

            echo rVert

            var texture = textureCoordinates[vt]

            glTexCoord2f(texture.u, texture.v)

            var normal = normals[vn]
            glNormal3f(normal.x, normal.y, normal.z)
            glVertex3f(rVert.x / 2, rVert.y / 2, rVert.z / 2)
        faceNum += 1
        echo "--------------------------------"

        glEnd()
        glFlush()

    # 60 FPS
    sleep(int(1000/60))
    glutPostRedisplay()

var argc: cint = 0


readObjFile()
glutInit(addr argc, nil)
glutInitWindowSize(500, 500)
discard glutCreateWindow("Nim + OpenGL")

glutDisplayFunc(display)

loadExtensions()
# glEnable(GL_DEPTH_TEST)
# glDepthFunc(GL_LESS)
glLoadIdentity()

glutMainLoop()

