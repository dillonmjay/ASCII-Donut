@echo off
setlocal

title Detailed 3D ASCII Donut - @dillonmjay
color 07
mode con: cols=100 lines=40

set "SELF=%~f0"

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command ^
"$source = Get-Content -LiteralPath $env:SELF -Raw; $marker = '###POWERSHELL###'; Invoke-Expression $source.Substring($source.LastIndexOf($marker) + $marker.Length)"

exit /b


###POWERSHELL###

$csharpCode = @'
using System;
using System.Text;
using System.Threading;

public static class DetailedDonut
{
    public static void Run()
    {
        const int width = 100;
        const int totalHeight = 38;
        const int drawingHeight = 34;

        const double thetaStep = 0.045;
        const double phiStep = 0.018;

        // Balanced rotation speed
        const double rotationSpeedA = 0.075;
        const double rotationSpeedB = 0.035;

        const int frameDelay = 18;

        // Detailed grayscale shading
        const string shades = " .,-~:;=!*#$%@";

        // Encoding-safe copyright symbol
        const string copyrightText =
            "Copyright \u00A9 2026 @dillonmjay";

        int thetaCount =
            (int)Math.Ceiling(
                (Math.PI * 2.0) / thetaStep
            );

        int phiCount =
            (int)Math.Ceiling(
                (Math.PI * 2.0) / phiStep
            );

        double[] sinTheta =
            new double[thetaCount];

        double[] cosTheta =
            new double[thetaCount];

        double[] sinPhi =
            new double[phiCount];

        double[] cosPhi =
            new double[phiCount];

        for (int i = 0; i < thetaCount; i++)
        {
            double theta = i * thetaStep;

            sinTheta[i] = Math.Sin(theta);
            cosTheta[i] = Math.Cos(theta);
        }

        for (int i = 0; i < phiCount; i++)
        {
            double phi = i * phiStep;

            sinPhi[i] = Math.Sin(phi);
            cosPhi[i] = Math.Cos(phi);
        }

        int screenSize =
            width * drawingHeight;

        double[] depthBuffer =
            new double[screenSize];

        double[] lightBuffer =
            new double[screenSize];

        int outputWidth = width + 1;

        char[] outputBuffer =
            new char[
                (outputWidth * totalHeight) - 1
            ];

        double angleA = 0.0;
        double angleB = 0.0;

        bool originalCursorVisibility =
            Console.CursorVisible;

        try
        {
            Console.OutputEncoding =
                new UTF8Encoding(false);

            Console.CursorVisible = false;
            Console.Clear();

            while (true)
            {
                Array.Clear(
                    depthBuffer,
                    0,
                    depthBuffer.Length
                );

                Array.Clear(
                    lightBuffer,
                    0,
                    lightBuffer.Length
                );

                for (
                    int i = 0;
                    i < outputBuffer.Length;
                    i++
                )
                {
                    outputBuffer[i] = ' ';
                }

                for (
                    int row = 0;
                    row < totalHeight - 1;
                    row++
                )
                {
                    outputBuffer[
                        (row * outputWidth) + width
                    ] = '\n';
                }

                double sinA = Math.Sin(angleA);
                double cosA = Math.Cos(angleA);

                double sinB = Math.Sin(angleB);
                double cosB = Math.Cos(angleB);

                for (
                    int thetaIndex = 0;
                    thetaIndex < thetaCount;
                    thetaIndex++
                )
                {
                    double sinT =
                        sinTheta[thetaIndex];

                    double cosT =
                        cosTheta[thetaIndex];

                    double tubeDistance =
                        cosT + 2.15;

                    for (
                        int phiIndex = 0;
                        phiIndex < phiCount;
                        phiIndex++
                    )
                    {
                        double sinP =
                            sinPhi[phiIndex];

                        double cosP =
                            cosPhi[phiIndex];

                        double depthValue =
                            sinP *
                            tubeDistance *
                            sinA +
                            sinT *
                            cosA +
                            5.0;

                        if (depthValue <= 0.0)
                        {
                            continue;
                        }

                        double inverseDepth =
                            1.0 / depthValue;

                        double rotatedY =
                            sinP *
                            tubeDistance *
                            cosA -
                            sinT *
                            sinA;

                        int screenX =
                            (width / 2) +
                            (int)
                            (
                                39.0 *
                                inverseDepth *
                                (
                                    cosP *
                                    tubeDistance *
                                    cosB -
                                    rotatedY *
                                    sinB
                                )
                            );

                        int screenY =
                            (drawingHeight / 2) +
                            (int)
                            (
                                18.0 *
                                inverseDepth *
                                (
                                    cosP *
                                    tubeDistance *
                                    sinB +
                                    rotatedY *
                                    cosB
                                )
                            );

                        if (
                            screenX < 0 ||
                            screenX >= width ||
                            screenY < 0 ||
                            screenY >= drawingHeight
                        )
                        {
                            continue;
                        }

                        int depthIndex =
                            screenX +
                            (screenY * width);

                        double surfaceLight =
                            (
                                (
                                    sinT *
                                    sinA -
                                    sinP *
                                    cosT *
                                    cosA
                                ) *
                                cosB
                            )
                            -
                            (
                                sinP *
                                cosT *
                                sinA
                            )
                            -
                            (
                                sinT *
                                cosA
                            )
                            -
                            (
                                cosP *
                                cosT *
                                sinB
                            );

                        double viewerHighlight =
                            Math.Max(
                                0.0,
                                inverseDepth - 0.17
                            ) * 3.0;

                        double finalLight =
                            surfaceLight +
                            viewerHighlight;

                        if (
                            inverseDepth >
                            depthBuffer[depthIndex]
                        )
                        {
                            depthBuffer[depthIndex] =
                                inverseDepth;

                            lightBuffer[depthIndex] =
                                finalLight;
                        }
                    }
                }

                for (
                    int y = 0;
                    y < drawingHeight;
                    y++
                )
                {
                    for (
                        int x = 0;
                        x < width;
                        x++
                    )
                    {
                        int screenIndex =
                            x + (y * width);

                        if (
                            depthBuffer[screenIndex]
                            <= 0.0
                        )
                        {
                            continue;
                        }

                        double brightness =
                            lightBuffer[screenIndex];

                        brightness =
                            (brightness + 1.1) / 2.2;

                        brightness =
                            Math.Max(
                                0.0,
                                Math.Min(
                                    1.0,
                                    brightness
                                )
                            );

                        brightness =
                            Math.Pow(
                                brightness,
                                0.72
                            );

                        int shadeIndex =
                            (int)
                            (
                                brightness *
                                (shades.Length - 1)
                            );

                        shadeIndex =
                            Math.Max(
                                0,
                                Math.Min(
                                    shades.Length - 1,
                                    shadeIndex
                                )
                            );

                        int outputIndex =
                            x +
                            (y * outputWidth);

                        outputBuffer[outputIndex] =
                            shades[shadeIndex];
                    }
                }

                int copyrightRow = 36;

                int copyrightColumn =
                    Math.Max(
                        0,
                        (width - copyrightText.Length)
                        / 2
                    );

                for (
                    int i = 0;
                    i < copyrightText.Length;
                    i++
                )
                {
                    int outputIndex =
                        copyrightColumn +
                        i +
                        (copyrightRow * outputWidth);

                    if (
                        outputIndex >= 0 &&
                        outputIndex <
                        outputBuffer.Length
                    )
                    {
                        outputBuffer[outputIndex] =
                            copyrightText[i];
                    }
                }

                Console.SetCursorPosition(0, 0);
                Console.Write(outputBuffer);

                angleA += rotationSpeedA;
                angleB += rotationSpeedB;

                if (angleA >= Math.PI * 2.0)
                {
                    angleA -= Math.PI * 2.0;
                }

                if (angleB >= Math.PI * 2.0)
                {
                    angleB -= Math.PI * 2.0;
                }

                Thread.Sleep(frameDelay);
            }
        }
        finally
        {
            Console.CursorVisible =
                originalCursorVisibility;

            Console.ResetColor();
            Console.Clear();
        }
    }
}
'@

Add-Type -TypeDefinition $csharpCode -Language CSharp

[DetailedDonut]::Run()
