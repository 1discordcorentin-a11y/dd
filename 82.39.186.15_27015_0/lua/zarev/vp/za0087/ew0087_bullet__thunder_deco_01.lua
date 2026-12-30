-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__thunder_deco_01.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r5 * 2.0)
			r8 = floor(r7)
			r7 = (r4 * 2.0)
			r9 = floor(r7)
			r7 = (r3 + (-0.79000002145767212))
			r10 = (r3 + 0)
			r11 = (r8 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r9 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, 0, 1.4299999475479126)
			r14 = fma(r10, 0, 1.4299999475479126)
			r15 = fma(r10, 0, 1.4299999475479126)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.15000000596046448))
			r16 = (r8 > 0.0)
			r8 = (r16 and 1.0 or 0.0)
			r16 = (r2 * 2.0)
			r17 = floor(r16)
			r16 = (0.0 - r13)
			r13 = (r16 + r9)
			r16 = fma(0.12903251856348191, r10, 1.4299999475479126)
			r9 = fma(0, r10, 1.4299999475479126)
			r18 = fma(0.12903251856348191, r10, 1.4299999475479126)
			r10 = (0.0 - r12)
			r12 = (r10 + r8)
			r8 = (r4 + r2)
			r10 = (r2 + r5)
			r19 = (r4 + r5)
			r20 = (r17 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(0.61904822725834219, r7, 1.559999942779541)
			r22 = fma(r8, 0.5, (-0.5))
			r8 = fma(r10, 0.5, (-0.5))
			r10 = fma(r19, 0.5, (-0.5))
			r19 = (r17 > 0.0)
			r17 = (r19 and 1.0 or 0.0)
			r19 = fma(0, r7, 1.4299999475479126)
			r23 = fma(0.61904822725834219, r7, 1.559999942779541)
			r7 = (r22 * 0)
			r22 = (r8 * 0)
			r8 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (0.0 - r21)
			r21 = (r26 + r17)
			r17 = (r1 * (-0.074000599547213899))
			r26 = (r3 >= 0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r3 + (-0.46000000834465027))
			r28 = (r3 >= 0.15000000596046448)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r27, (-1.4299999475479126), 1.4299999475479126)
			r30 = exp2(r17)
			r17 = fma(r27, (-1.4299999475479126), 1.4299999475479126)
			r31 = fma(r27, (-1.4299999475479126), 1.4299999475479126)
			r32 = fma(0.27272700179707998, r26, 1.4700000286102295)
			r33 = fma(0, r26, 1.4299999475479126)
			r34 = fma(0.27272700179707998, r26, 1.4700000286102295)
			r26 = (0.0 - r29)
			r35 = fma(r27, r26, r27)
			r27 = (r3 >= 0.46000000834465027)
			r26 = (r27 and 1.0 or 0.0)
			r27 = (r21 * 1)
			r21 = (r12 * 0)
			r12 = fma(r11, r35, r28)
			r28 = fma(r14, r35, r17)
			r14 = fma(r15, r35, r31)
			r31 = (0.0 - r26)
			r35 = fma(r29, r31, r29)
			r31 = fma(r7, 2.0, 0)
			r7 = (r3 >= 0.79000002145767212)
			r29 = (r7 and 1.0 or 0.0)
			r7 = fma(r30, (-19.999995231629555), 19.999995231629555)
			r30 = A.ScaleAttr[4]
			r15 = (r27 * r10)
			r17 = fma(r16, r35, r12)
			r16 = fma(r9, r35, r28)
			r28 = fma(r18, r35, r14)
			r14 = A.LocalPosAttr[1]
			r35 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r9 = (0.0 - r29)
			r12 = fma(r26, r9, r26)
			r26 = (r31 * r27)
			r27 = fma(r22, 2.0, 0)
			r22 = fma(r8, 2.0, 0)
			r8 = fma(r15, (-2.0), r10)
			r10 = (r13 * 1)
			r13 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r11 = fma(r32, r12, r17)
			r32 = A.EmtMat2Attr[1]
			r17 = A.EmtMat2Attr[2]
			r36 = A.EmtMat2Attr[3]
			r37 = A.EmtMat2Attr[4]
			r38 = fma(r33, r12, r16)
			r33 = fma(r34, r12, r28)
			r34 = A.EmtMat1Attr[1]
			r28 = A.EmtMat1Attr[2]
			r12 = A.EmtMat1Attr[3]
			r16 = A.EmtMat1Attr[4]
			r39 = fma(r26, (-2.0), r31)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = A.EmtMat0Attr[1]
			r31 = A.EmtMat0Attr[2]
			r40 = A.EmtMat0Attr[3]
			r41 = A.EmtMat0Attr[4]
			r42 = (r1 + D[2][4])
			r1 = (r22 * r10)
			r43 = (r10 * r25)
			r10 = (r27 * r21)
			r44 = (r21 * r24)
			r21 = (0.0 - r3)
			r45 = fma(r29, r21, r29)
			r21 = fma(r1, (-2.0), r22)
			r22 = fma(r43, (-2.0), r25)
			r25 = fma(r10, (-2.0), r27)
			r27 = fma(r44, (-2.0), r24)
			r24 = fma(r20, r45, r11)
			r20 = fma(r19, r45, r38)
			r38 = fma(r23, r45, r33)
			r23 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r42 * (-3.3219280733895316))
			r45 = exp2(r2)
			r2 = fma((-0.43429447842558044), r45, 0.43429447842558044)
			r45 = (0.0 - r2)
			r2 = (r42 + r45)
			r45 = (r2 * 1.1111111129507607)
			r2 = (r45 * 0)
			r45 = (r2 * 0)
			r33 = (r2 * (-1))
			r19 = (r2 * 0)
			r2 = (r42 * (-3.3219280733895316))
			r42 = exp2(r2)
			r2 = fma(r42, (-1.1111111129507607), 1.1111111129507607)
			r42 = fma(r4, 0, r27)
			r4 = fma(r2, r13, r45)
			r13 = A.ScaleAttr[2]
			r45 = fma(r2, r15, r33)
			r15 = A.ScaleAttr[3]
			r33 = fma(r23, 0, r8)
			r8 = abs(W[16][1])
			r23 = (0.0 == r8)
			r8 = (r5 + (-0.5))
			r5 = fma(r4, r30, r14)
			r14 = fma(r2, r9, r19)
			r9 = fma(r45, r30, r35)
			r35 = fma(r39, r7, r33)
			r33 = fma(r3, 1.690000057220459, r24)
			r24 = fma(r8, 0, r22)
			r8 = (r5 * r32)
			r32 = (r5 * r34)
			r34 = (r5 * r26)
			r5 = fma(r14, r30, r18)
			r14 = fma(r3, 1.4299999475479126, r20)
			r20 = fma(r3, 1.690000057220459, r38)
			r38 = fma(r9, r17, r8)
			r8 = fma(r9, r28, r32)
			r32 = abs(W[16][3])
			r28 = (0.0 == r32)
			r32 = (r28 and r23)
			r28 = fma(r9, r31, r34)
			r34 = (r6 * r33)
			r33 = fma(r25, r7, r42)
			r25 = fma(r5, r36, r38)
			r36 = fma(r5, r12, r8)
			r12 = (r14 * r13)
			r14 = fma(r5, r40, r28)
			r28 = (r20 * r15)
			r20 = fma(r21, r7, r24)
			K[10] = (r25 + r37)
			K[13] = (r36 + r16)
			K[20] = (r34 * D[3][2])
			K[7] = (r14 + r41)
			K[21] = (r12 * D[3][3])
			K[9] = (r28 * D[3][4])
			if r32 then
				r32 = (0.0 > W[16][3])
				r28 = (0.0 > W[16][1])
				r12 = (not r32)
				r32 = (r12 and 0.0 or 3.1415927410125732)
				r12 = r32
				if r28 then
					r28 = (0.0 - r32)
					r32 = (r28 + (-0.0))
					r12 = r32
				end
				r32 = r12
			else
				r12 = abs(W[16][1])
				r28 = (i2f(2139095040) == r12)
				r12 = abs(W[16][3])
				r41 = (i2f(2139095040) == r12)
				r12 = (r41 and r28)
				if r12 then
					r12 = (0.0 > W[16][3])
					r41 = (0.0 > W[16][1])
					r28 = (not r12)
					r12 = (r28 and 0.785398185 or 2.356194496154785)
					r28 = r12
					if r41 then
						r41 = (0.0 - r12)
						r12 = (r41 + (-0.0))
						r28 = r12
					end
					r32 = r28
				else
					r28 = (0.0 > W[16][3])
					r12 = abs(W[16][1])
					r41 = abs(W[16][3])
					r14 = mx(r12, r41)
					r12 = abs(W[16][1])
					r41 = abs(W[16][3])
					r34 = mn(r12, r41)
					r41 = (r14 >= 16.0)
					r12 = r14
					r36 = r34
					if r41 then
						r16 = (r14 * 0.0625)
						r12 = r16
					end
					if r41 then
						r41 = (r34 * 0.0625)
						r36 = r41
					end
					r41 = (1.0 / r12)
					r12 = abs(W[16][1])
					r34 = abs(W[16][3])
					r16 = (r12 > r34)
					r34 = (r41 * r36)
					r41 = (r34 * r34)
					r36 = (r41 + 11.3353882)
					r12 = fma(r41, (-0.8233629465103149), (-5.67486715))
					r14 = fma(r41, r36, 28.84246826171875)
					r36 = fma(r41, r12, (-6.565555095672607))
					r12 = fma(r41, r14, 19.696670532226562)
					r14 = (r41 * r36)
					r36 = (1.0 / r12)
					r12 = (r34 * r14)
					r14 = fma(r12, r36, r34)
					r12 = r14
					if r16 then
						r16 = (0.0 - r14)
						r14 = (r16 + 1.57079637)
						r12 = r14
					end
					r14 = (0.0 > W[16][1])
					r16 = r12
					if r28 then
						r28 = (0.0 - r12)
						r12 = (r28 + 3.14159274)
						r16 = r12
					end
					r32 = r16
					if r14 then
						r14 = (0.0 - r16)
						r16 = (r14 + (-0.0))
						r32 = r16
					end
				end
			end
			r16 = (r33 + r32)
			r32 = cos(r20)
			r33 = sin(r35)
			r14 = cos(r35)
			r35 = cos(r16)
			r12 = sin(r16)
			r16 = (r14 * r35)
			K[14] = (r32 * r35)
			K[19] = sin(r20)
			K[17] = (r32 * r14)
			r20 = (r33 * r12)
			r28 = (r33 * r35)
			K[11] = (r32 * r33)
			r33 = (r14 * r12)
			K[8] = (r32 * r12)
			K[12] = fma(K[19], r16, r20)
			r12 = (0.0 - r33)
			K[18] = fma(K[19], r28, r12)
			r12 = (0.0 - r28)
			K[16] = fma(K[19], r33, r12)
			K[15] = fma(K[19], r20, r16)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0.20000000298023224, r5)
			r5 = fma(0.5, (-0.30000001192092896), r6)
			r6 = (K[9] * r7)
			r7 = (K[20] * r8)
			r8 = (K[21] * r5)
			r5 = (0.0 - r8)
			r9 = (K[19] * r5)
			r5 = (r8 * K[17])
			r10 = (r8 * K[11])
			r8 = fma(r7, K[14], r9)
			r9 = fma(r7, K[12], r5)
			r5 = fma(r7, K[18], r10)
			r7 = fma(K[8], r6, r8)
			r8 = fma(K[16], r6, r9)
			r9 = fma(K[15], r6, r5)
			r5 = (K[7] + r7)
			r7 = (K[13] + r8)
			r8 = (K[10] + r9)
			r9 = (r5 * W[0][1])
			r6 = (r5 * W[1][1])
			r10 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r12 = fma(r7, W[0][2], r9)
			r9 = fma(r7, W[1][2], r6)
			r6 = fma(r7, W[2][2], r10)
			r10 = (r5 * W[3][1])
			r13 = fma(r7, W[9][2], r11)
			r11 = fma(r8, W[0][3], r12)
			r12 = fma(r8, W[1][3], r9)
			r9 = fma(r8, W[2][3], r6)
			r6 = fma(r7, W[3][2], r10)
			r10 = fma(r8, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = fma(r8, W[3][3], r6)
			r6 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r9 + W[3][4])
			r9 = fma(r11, W[7][2], r6)
			r6 = fma(r11, W[6][2], r14)
			r14 = fma(r13, W[7][3], r9)
			r9 = (r5 * W[11][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r13, W[6][3], r6)
			r13 = fma(r12, W[7][4], r14)
			r14 = fma(r7, W[11][2], r9)
			r9 = (1.0 / r13)
			r13 = fma(r7, W[8][2], r11)
			r7 = fma(r12, W[6][4], r5)
			r5 = (r10 + W[9][4])
			r10 = fma(r8, W[11][3], r14)
			r14 = fma(r8, W[8][3], r13)
			r13 = (r10 + W[11][4])
			r10 = (r7 * r9)
			r7 = (r14 + W[8][4])
			r14 = (r10 * r13)
			r2 = r7
			r4 = r5
			r1 = r14
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

