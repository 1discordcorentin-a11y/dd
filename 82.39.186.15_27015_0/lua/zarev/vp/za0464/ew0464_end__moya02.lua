-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__moya02.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r3 + 0)
			r9 = (r4 + r5)
			r10 = (r5 + r2)
			r11 = (r4 + r2)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r8 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, (-1.7272727149577178), 1)
			r14 = (r8 > 0.0)
			r8 = (r14 and 1.0 or 0.0)
			r14 = (r5 * 2.0)
			r15 = floor(r14)
			r14 = fma(r7, (-1.7272727149577178), 1)
			r16 = (0.0 - r13)
			r13 = (r16 + r8)
			r16 = (r3 + (-0.10999999940395355))
			r8 = fma(r7, (-1.7272727149577178), 1)
			r7 = (r3 + (-0.28999999165534973))
			r17 = fma((-0.72222222682134618), r16, 0.81000000238418579)
			r18 = fma((-0.72222222682134618), r16, 0.81000000238418579)
			r19 = fma((-0.72222222682134618), r16, 0.81000000238418579)
			r16 = (r2 * 2.0)
			r20 = floor(r16)
			r16 = (r15 < 0.0)
			r21 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, (-0.26760562729963216), 0.68000000715255737)
			r22 = (r15 > 0.0)
			r15 = (r22 and 1.0 or 0.0)
			r22 = fma(r7, (-0.26760562729963216), 0.68000000715255737)
			r23 = fma(r7, (-0.26760562729963216), 0.68000000715255737)
			r7 = (r12 * 0)
			r12 = (r3 >= 0)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r21)
			r21 = (r12 + r15)
			r15 = (r9 * 0)
			r9 = (r20 < 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r20 > 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r10 * 0)
			r10 = (r3 >= 0.10999999940395355)
			r25 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r12)
			r12 = (r10 + r20)
			r20 = fma(r24, (-1), 1)
			r10 = fma(r24, (-1), 1)
			r26 = fma(r24, (-1), 1)
			r27 = (0.0 - r25)
			r28 = fma(r24, r27, r24)
			r27 = (r21 * 0)
			r21 = (r3 >= 0.28999999165534973)
			r24 = (r21 and 1.0 or 0.0)
			r21 = fma(r7, 2.0, 0)
			r7 = fma(r15, 2.0, 0)
			r15 = fma(r9, 2.0, 0)
			r9 = fma(r11, r28, r20)
			r20 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = A.ScaleAttr[3]
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r24)
			r32 = fma(r25, r31, r25)
			r25 = fma(r14, r28, r10)
			r14 = fma(r8, r28, r26)
			r8 = A.ScaleAttr[2]
			r26 = (r12 * 0)
			r12 = A.ScaleAttr[4]
			r28 = fma(r17, r32, r9)
			r17 = (0.0 - r3)
			r9 = fma(r24, r17, r24)
			r24 = fma(r18, r32, r25)
			r18 = fma(r19, r32, r14)
			r32 = (r13 * 0)
			r13 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r25 = (r1 + D[2][4])
			r17 = (r21 * r27)
			r10 = fma(r16, r9, r28)
			r16 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r33 = fma(r22, r9, r24)
			r22 = fma(r23, r9, r18)
			r9 = (r7 * r26)
			r18 = (r25 * r25)
			r23 = fma(r17, (-2.0), r21)
			r21 = (r15 * r32)
			r17 = (r26 * r11)
			r26 = (r32 * r29)
			r32 = fma(r9, (-2.0), r7)
			r9 = (r18 * 0)
			r18 = (r27 * r20)
			r27 = fma(r21, (-2.0), r15)
			r15 = fma(r17, (-2.0), r11)
			r17 = fma(r26, (-2.0), r29)
			r29 = (r9 * 0.5)
			r26 = (r29 * 0)
			r29 = (r9 * 0.5)
			r11 = (r29 * (-1))
			r29 = fma(r18, (-2.0), r20)
			r20 = (r9 * 0.5)
			r9 = (r20 * 0)
			r20 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r3, 0.49000000953674316, r33)
			r33 = fma(r25, r13, r26)
			r13 = fma(r3, 0.49000000953674316, r10)
			r10 = fma(r20, 0, r17)
			r20 = fma(r2, 0, r29)
			r29 = fma(r4, 0, r15)
			r4 = fma(r25, r14, r11)
			r11 = (r5 * r8)
			r5 = fma(r25, r19, r9)
			r9 = fma(r27, r1, r10)
			r10 = fma(r23, r1, r20)
			r20 = fma(r32, r1, r29)
			r32 = fma(r33, r12, r16)
			r16 = fma(r3, 0.49000000953674316, r22)
			r22 = (r6 * r13)
			r13 = fma(r4, r12, r28)
			K[11] = (r11 * D[3][3])
			r11 = cos(r9)
			r28 = sin(r9)
			r9 = (r16 * r30)
			r30 = sin(r10)
			r16 = cos(r10)
			K[21] = (r22 * D[3][2])
			r22 = cos(r20)
			r10 = (r32 * D[6][1])
			r4 = sin(r20)
			r20 = (r32 * D[4][1])
			r6 = (r32 * D[5][1])
			K[13] = (r9 * D[3][4])
			r9 = fma(r5, r12, r31)
			r31 = fma(r13, D[6][2], r10)
			r10 = fma(r13, D[5][2], r6)
			K[8] = (r11 * r30)
			r6 = fma(r13, D[4][2], r20)
			r20 = (r30 * r22)
			r13 = (r30 * r4)
			K[20] = (r11 * r16)
			r30 = (r16 * r4)
			r12 = (r16 * r22)
			r16 = fma(r9, D[6][3], r31)
			K[16] = (r11 * r22)
			K[18] = (r11 * r4)
			r4 = fma(r9, D[5][3], r10)
			r10 = fma(r9, D[4][3], r6)
			K[12] = fma(r28, r12, r13)
			K[9] = fma(r28, r13, r12)
			K[10] = (0.0 - r28)
			r13 = (0.0 - r30)
			K[17] = fma(r28, r20, r13)
			r13 = (0.0 - r20)
			K[19] = fma(r28, r30, r13)
			K[15] = (r10 + D[4][4])
			K[7] = (r4 + D[5][4])
			K[14] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r6)
			r6 = (K[11] * r8)
			r8 = (K[13] * r7)
			r7 = (r6 * K[10])
			r9 = (r6 * K[20])
			r10 = (r6 * K[8])
			r6 = fma(r5, K[16], r7)
			r7 = fma(r5, K[12], r9)
			r9 = fma(r5, K[17], r10)
			r10 = fma(K[18], r8, r6)
			r6 = fma(r8, K[19], r7)
			r7 = (r10 * W[12][1])
			r5 = fma(r8, K[9], r9)
			r9 = (r10 * W[13][1])
			r8 = fma(r6, W[12][2], r7)
			r7 = (r10 * W[14][1])
			r10 = fma(r6, W[13][2], r9)
			r9 = fma(r5, W[12][3], r8)
			r8 = fma(r6, W[14][2], r7)
			r7 = fma(r5, W[13][3], r10)
			r10 = (r9 + W[12][4])
			r9 = fma(r5, W[14][3], r8)
			r8 = (r7 + W[13][4])
			r7 = (K[15] + r10)
			r10 = (r9 + W[14][4])
			r9 = (K[7] + r8)
			r8 = (r7 * W[9][1])
			r5 = (K[14] + r10)
			r10 = (r7 * W[8][1])
			r6 = fma(r9, W[9][2], r8)
			r8 = (r7 * W[10][1])
			r11 = fma(r9, W[8][2], r10)
			r10 = fma(r5, W[9][3], r6)
			r6 = (r7 * W[11][1])
			r7 = fma(r9, W[10][2], r8)
			r8 = fma(r5, W[8][3], r11)
			r11 = (r10 + W[9][4])
			r10 = fma(r9, W[11][2], r6)
			r9 = fma(r5, W[10][3], r7)
			r7 = (r8 + W[8][4])
			r8 = fma(r5, W[11][3], r10)
			r5 = (r9 + W[10][4])
			r9 = (r8 + W[11][4])
			r2 = r7
			r4 = r11
			r1 = r5
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

