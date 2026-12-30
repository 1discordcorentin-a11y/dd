-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_hit__riing_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r8 = (r4 + r5)
			r9 = floor(r7)
			r7 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r3 + 0)
			r12 = (r9 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r9 > 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = (r5 * 2.0)
			r14 = fma(3.0399999618530273, r10, 0)
			r15 = floor(r12)
			r12 = fma(3.0399999618530273, r10, 0)
			r16 = fma(3.0399999618530273, r10, 0)
			r10 = (r3 + (-0.44999998807907104))
			r17 = (r3 + (-0.60000002384185791))
			r18 = (0.0 - r13)
			r13 = (r18 + r9)
			r18 = (r2 * 2.0)
			r9 = floor(r18)
			r18 = fma(r10, 0.46666650772098517, 0.92000001668930054)
			r19 = fma(r10, 0.46666650772098517, 0.92000001668930054)
			r20 = fma(r10, 0.46666650772098517, 0.92000001668930054)
			r10 = fma(0.17499984353779813, r17, 0.99000000953674316)
			r21 = fma(0.17499984353779813, r17, 0.99000000953674316)
			r22 = fma(0.17499984353779813, r17, 0.99000000953674316)
			r17 = (r11 * 0)
			r11 = (r15 < 0.0)
			r23 = (r11 and 1.0 or 0.0)
			r11 = (r8 * 0)
			r8 = (r3 + (-0.25))
			r24 = (r15 > 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = (r7 * 0)
			r7 = (r9 > 0.0)
			r25 = (r7 and 1.0 or 0.0)
			r7 = fma(0.80000017881394503, r8, 0.75999999046325684)
			r26 = fma(0.80000017881394503, r8, 0.75999999046325684)
			r27 = fma(0.80000017881394503, r8, 0.75999999046325684)
			r8 = (r9 < 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r23)
			r23 = (r8 + r15)
			r8 = (r1 * (-0.014499555797527194))
			r1 = (r3 >= 0)
			r15 = (r1 and 1.0 or 0.0)
			r1 = (0.0 - r9)
			r9 = (r1 + r25)
			r25 = (r3 >= 0.25)
			r1 = (r25 and 1.0 or 0.0)
			r25 = fma(r11, 2.0, 0)
			r11 = fma(r17, 2.0, 0)
			r17 = exp2(r8)
			r8 = fma(r24, 2.0, 0)
			r24 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r15, 0, 0)
			r31 = fma(r15, 0, 0)
			r32 = fma(r15, 0, 0)
			r33 = (0.0 - r15)
			r34 = fma(r1, r33, r15)
			r33 = (r3 >= 0.44999998807907104)
			r15 = (r33 and 1.0 or 0.0)
			r33 = (r23 * 1)
			r23 = (r9 * 1)
			r9 = fma(r14, r34, r32)
			r32 = fma(r12, r34, r30)
			r12 = fma(r16, r34, r31)
			r16 = (r11 * r33)
			r34 = (0.0 - r15)
			r31 = fma(r1, r34, r1)
			r34 = (r3 >= 0.60000002384185791)
			r1 = (r34 and 1.0 or 0.0)
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = fma(r16, (-2.0), r11)
			r16 = fma(r17, (-100.00009536752259), 100.00009536752259)
			r17 = fma(r7, r31, r9)
			r9 = (0.0 - r1)
			r7 = fma(r15, r9, r15)
			r9 = fma(r26, r31, r32)
			r32 = fma(r27, r31, r12)
			r27 = (r13 * 1)
			r13 = (r25 * r23)
			r31 = (r33 * r24)
			r33 = fma(r18, r7, r17)
			r18 = fma(r19, r7, r9)
			r9 = A.ScaleAttr[3]
			r19 = fma(r20, r7, r32)
			r32 = A.ScaleAttr[2]
			r7 = (r8 * r27)
			r20 = (r27 * r29)
			r27 = (r23 * r28)
			r23 = (0.0 - r3)
			r17 = fma(r1, r23, r1)
			r1 = fma(r31, (-2.0), r24)
			r31 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r20, (-2.0), r29)
			r29 = fma(r27, (-2.0), r28)
			r28 = (r5 + (-0.5))
			r5 = fma(r10, r17, r33)
			r10 = fma(r21, r17, r18)
			r21 = fma(r13, (-2.0), r25)
			r13 = fma(r7, (-2.0), r8)
			r7 = fma(r31, 0, r4)
			r4 = fma(r2, 0, r1)
			r2 = fma(r28, 6.2831854820251465, r29)
			r29 = fma(r22, r17, r19)
			r19 = fma(r3, 1.059999942779541, r5)
			r5 = fma(r3, 1.059999942779541, r10)
			r10 = fma(r13, r16, r7)
			r7 = fma(r34, r16, r4)
			r4 = fma(r21, r16, r2)
			r2 = fma(r3, 1.059999942779541, r29)
			r29 = A.EmtMat0Attr[1]
			r3 = A.EmtMat0Attr[2]
			r21 = A.EmtMat0Attr[3]
			r16 = A.EmtMat0Attr[4]
			r34 = (r6 * r19)
			r19 = (r5 * r32)
			r5 = cos(r10)
			r32 = (r2 * r9)
			r9 = cos(r7)
			r2 = sin(r7)
			K[20] = (r34 * D[3][2])
			r34 = sin(r10)
			K[7] = (r19 * D[3][3])
			r19 = cos(r4)
			r10 = sin(r4)
			K[10] = (r32 * D[3][4])
			r32 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r6 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r22 = A.EmtMat1Attr[4]
			K[14] = (r5 * r9)
			K[13] = (r5 * r2)
			K[12] = (0.0 - r34)
			r28 = (r9 * r19)
			K[9] = (r5 * r19)
			r1 = (r2 * r10)
			r31 = (r2 * r19)
			r2 = A.EmtMat2Attr[1]
			r19 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r25 = A.EmtMat2Attr[4]
			r18 = (r9 * r10)
			K[17] = (r5 * r10)
			K[21] = fma(r34, r28, r1)
			r5 = (0.0 - r18)
			K[11] = fma(r34, r31, r5)
			r5 = (0.0 - r31)
			K[19] = fma(r34, r18, r5)
			K[8] = fma(r34, r1, r28)
			r34 = (r32 * r29)
			r29 = fma(r4, r3, r34)
			r34 = (r32 * r6)
			r6 = fma(r7, r21, r29)
			r29 = (r32 * r2)
			r32 = fma(r4, r13, r34)
			K[18] = (r6 + r16)
			r16 = fma(r4, r19, r29)
			r4 = fma(r7, r17, r32)
			r32 = fma(r7, r8, r16)
			K[16] = (r4 + r22)
			K[15] = (r32 + r25)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r8)
			r8 = (K[7] * r5)
			r5 = (K[10] * r7)
			r7 = (r8 * K[12])
			r9 = (r8 * K[14])
			r10 = fma(r6, K[9], r7)
			r7 = (r8 * K[13])
			r8 = fma(K[17], r5, r10)
			r10 = fma(r6, K[21], r9)
			r9 = fma(r6, K[11], r7)
			r6 = (r8 * W[12][1])
			r7 = fma(K[19], r5, r10)
			r10 = (r8 * W[13][1])
			r11 = fma(K[8], r5, r9)
			r5 = (r8 * W[14][1])
			r8 = fma(r7, W[12][2], r6)
			r6 = fma(r7, W[13][2], r10)
			r10 = fma(r7, W[14][2], r5)
			r7 = fma(r11, W[12][3], r8)
			r8 = fma(r11, W[13][3], r6)
			r6 = fma(r11, W[14][3], r10)
			r10 = (r7 + W[12][4])
			r7 = (r8 + W[13][4])
			r8 = (r6 + W[14][4])
			r6 = (K[18] + r10)
			r10 = (K[16] + r7)
			r7 = (r6 * W[11][1])
			r11 = (r6 * W[10][1])
			r5 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r6 = (K[15] + r8)
			r8 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[10][2], r11)
			r11 = fma(r10, W[9][2], r5)
			r5 = fma(r10, W[8][2], r9)
			r9 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[10][3], r7)
			r7 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r5)
			r6 = (r9 + W[11][4])
			r9 = (r8 + W[10][4])
			r8 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r3 = r7
			r2 = r8
			r1 = r9
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

