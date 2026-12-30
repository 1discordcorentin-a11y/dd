-- oink.industries
-- lua source: lua/zarev/vp/za0425/ew0425_attack__ground.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = (r4 * r4)
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = fma(r6, r6, r12)
			r12 = fma(r7, r7, r13)
			r13 = A.RandomAttr[1]
			r16 = fma(r8, r8, r14)
			r14 = fma(r9, r9, r15)
			r15 = fma(r10, r10, r12)
			r12 = sqrt(r14)
			r17 = fma(r11, r11, r16)
			r16 = sqrt(r15)
			r18 = sqrt(r17)
			r19 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r20 = (r16 > 0.0)
			r21 = (r18 > 0.0)
			r22 = mn(0.0, r13)
			r23 = r14
			r24 = r18
			r18 = r16
			if r19 then
				r16 = rsq(r14)
				r23 = r16
			end
			if r20 then
				r16 = rsq(r15)
				r15 = r16
			else
				r15 = 0
			end
			r16 = r15
			if (not r19) then
				r24 = 0
			end
			K[13] = r24
			if r21 then
				r24 = rsq(r17)
				r17 = r24
			else
				r17 = 0
			end
			r24 = r17
			if (not r19) then
				r18 = 0
			end
			r17 = (r22 + (-0.0))
			r22 = clamp(r17, 0.0, 1.0)
			K[11] = r18
			if (not r20) then
				r16 = 0
			end
			K[21] = r16
			if (not r21) then
				r24 = 0
			end
			K[28] = r24
			r18 = (r22 + r12)
			if r19 then
				r22 = (r23 * r4)
				K[11] = r22
			end
			if r19 then
				r22 = (r23 * r6)
				K[13] = r22
			end
			if r20 then
				r22 = (r16 * r2)
				K[26] = r22
			else
				K[26] = 0
			end
			if r20 then
				r22 = (r16 * r7)
				K[18] = r22
			else
				K[18] = 0
			end
			if r21 then
				r22 = (r24 * r5)
				r12 = r22
			else
				r12 = 0
			end
			K[24] = r12
			if r21 then
				r12 = (r24 * r8)
				K[16] = r12
			else
				K[16] = 0
			end
			if r19 then
				r19 = (r23 * r9)
				K[30] = r19
			else
				K[30] = 0
			end
			if r20 then
				r20 = (r16 * r10)
				K[21] = r20
			end
			if r21 then
				r20 = (r24 * r11)
				K[28] = r20
			end
			if (not r21) then
				K[24] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r20 = A.RandomAttr[3]
			r24 = (r13 * 2.0)
			r16 = floor(r24)
			r24 = (r21 * 2.0)
			r19 = floor(r24)
			r24 = (r3 + 0)
			r23 = (r16 > 0.0)
			r12 = (r23 and 1.0 or 0.0)
			r23 = (r16 < 0.0)
			r16 = (r23 and 1.0 or 0.0)
			r23 = fma(r24, 1.954545497647987, 0.37000000476837158)
			r22 = fma(r24, 0.9545456331130896, 0.77999997138977051)
			r17 = fma(r24, 1.954545497647987, 0.37000000476837158)
			r24 = (r20 * 2.0)
			r15 = (0.0 - r16)
			r16 = (r12 + r15)
			r15 = floor(r24)
			r24 = (r19 > 0.0)
			r12 = (r24 and 1.0 or 0.0)
			r24 = (r3 + (-0.2199999988079071))
			r14 = (r19 < 0.0)
			r19 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.60000002384185791))
			r25 = fma(r24, 1.07894736635718, 0.80000001192092896)
			r26 = (0.0 - r19)
			r19 = (r12 + r26)
			r26 = fma(r24, 0.15789457586004202, 0.99000000953674316)
			r12 = fma(r24, 1.07894736635718, 0.80000001192092896)
			r24 = (r15 > 0.0)
			r27 = (r24 and 1.0 or 0.0)
			r24 = fma(r14, 0.32500000745058105, 1.2100000381469727)
			r28 = (r15 < 0.0)
			r15 = (r28 and 1.0 or 0.0)
			r28 = (r13 + r21)
			r29 = fma(r14, 0.32500000745058105, 1.2100000381469727)
			r30 = fma(r14, (-0.94999989569186538), 1.0499999523162842)
			r14 = (r3 >= 0)
			r31 = (r14 and 1.0 or 0.0)
			r14 = fma(r28, 0.5, (-0.5))
			r28 = (r3 >= 0.2199999988079071)
			r32 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r15)
			r15 = (r27 + r28)
			r27 = (r13 + r20)
			r28 = (r19 * 0)
			r19 = fma(r31, (-0.37000000476837158), 0.37000000476837158)
			r33 = fma(r31, (-0.77999997138977051), 0.77999997138977051)
			r34 = fma(r31, (-0.37000000476837158), 0.37000000476837158)
			r35 = (0.0 - r32)
			r36 = fma(r31, r35, r31)
			r31 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r21 + r20)
			r39 = fma(r27, 0.5, (-0.5))
			r27 = fma(r23, r36, r19)
			r23 = (r3 >= 0.60000002384185791)
			r19 = (r23 and 1.0 or 0.0)
			r23 = fma(r38, 0.5, (-0.5))
			r38 = fma(r22, r36, r33)
			r22 = (r39 * 0)
			r39 = (0.0 - r19)
			r33 = fma(r32, r39, r32)
			r32 = (r23 * 0)
			r23 = fma(r31, 2.0, 0)
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = fma(r17, r36, r34)
			r34 = fma(r22, 2.0, 0)
			r22 = (r16 * 0)
			r16 = fma(r32, 2.0, 0)
			r32 = fma(r26, r33, r38)
			r26 = (0.0 - r3)
			r38 = fma(r19, r26, r19)
			r26 = (r15 * 0)
			r15 = fma(r25, r33, r27)
			r25 = (r28 * r14)
			r27 = fma(r12, r33, r31)
			r12 = (r34 * r22)
			r31 = fma(r38, r30, r32)
			r32 = (r22 * r37)
			r22 = fma(r25, (-2.0), r14)
			r14 = A.ScaleAttr[2]
			r25 = (r26 * r35)
			r30 = fma(r38, r29, r15)
			r29 = fma(r38, r24, r27)
			r38 = (r20 + (-0.5))
			r20 = fma(r32, (-2.0), r37)
			r32 = (r16 * r26)
			r26 = fma(r25, (-2.0), r35)
			r35 = (r21 + (-0.5))
			r21 = (r23 * r28)
			r28 = (r13 + (-0.5))
			r13 = fma(r12, (-2.0), r34)
			r12 = fma(r38, 0, r20)
			r38 = fma(r32, (-2.0), r16)
			r16 = fma(r35, 6.2831854820251465, r26)
			r35 = A.ScaleAttr[3]
			r26 = fma(r21, (-2.0), r23)
			r21 = fma(r28, 0, r22)
			r22 = fma(r13, r1, r12)
			r12 = fma(r3, 0.67000001668930054, r31)
			r31 = fma(r38, r1, r16)
			r16 = fma(r3, 1.3400000333786011, r29)
			r29 = fma(r26, r1, r21)
			r26 = (r12 * r14)
			r14 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r38 = sin(r22)
			r13 = fma(r3, 1.3400000333786011, r30)
			r30 = cos(r22)
			r22 = (r1 + D[2][4])
			r1 = sin(r31)
			r3 = cos(r31)
			K[8] = (r26 * D[3][3])
			r26 = A.ScaleAttr[4]
			K[27] = sin(r29)
			r31 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r32 = (r22 * r22)
			r20 = (r18 * r13)
			r13 = cos(r29)
			r29 = (r16 * r35)
			r35 = (r1 * r30)
			r16 = (r32 * 0)
			r32 = (r38 * r3)
			K[29] = (r20 * D[3][2])
			r20 = (r3 * r30)
			r18 = (r38 * r1)
			r34 = (r16 * 0.5)
			r25 = (r34 * 0)
			r34 = (r16 * 0.5)
			r37 = (r34 * (-1))
			r34 = (0.0 - r32)
			K[14] = fma(K[27], r35, r34)
			r34 = (r16 * 0.5)
			r16 = (r34 * 0)
			K[12] = (r13 * r30)
			K[22] = (r29 * D[3][4])
			K[23] = fma(K[27], r18, r20)
			r29 = fma(r22, r12, r37)
			r12 = fma(r22, r14, r25)
			K[19] = (r13 * r38)
			K[25] = fma(K[27], r20, r18)
			K[7] = (r13 * r1)
			r1 = fma(r22, r21, r16)
			r22 = fma(r12, r26, r31)
			r12 = (0.0 - r35)
			K[9] = fma(K[27], r32, r12)
			r12 = fma(r29, r26, r28)
			r29 = fma(r1, r26, r23)
			r1 = (r22 * r9)
			r9 = (r22 * r6)
			K[17] = (r13 * r3)
			r13 = (r22 * r4)
			r22 = fma(r12, r10, r1)
			r1 = fma(r12, r2, r13)
			r13 = fma(r12, r7, r9)
			r9 = fma(r29, r5, r1)
			r1 = fma(r29, r8, r13)
			K[20] = (r9 + D[4][4])
			K[15] = (r1 + D[5][4])
			r1 = fma(r29, r11, r22)
			K[10] = (r1 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[29] * r8)
			r8 = (r6 * K[14])
			r9 = (r6 * K[12])
			r10 = (K[22] * r7)
			r7 = fma(r5, K[23], r8)
			r8 = fma(r5, K[19], r9)
			r9 = (r6 * K[25])
			r11 = fma(K[7], r10, r7)
			r7 = (0.0 - r10)
			r12 = fma(K[27], r7, r8)
			r8 = fma(r5, K[9], r9)
			r9 = (0.0 + r11)
			r11 = (0.0 * r6)
			r6 = (0.0 + r12)
			r12 = fma(K[17], r10, r8)
			r8 = (r9 * K[11])
			r7 = fma(0.0, r5, r11)
			r5 = (r9 * K[13])
			r11 = (0.0 + r12)
			r12 = fma(r6, K[26], r8)
			r8 = fma(0.0, r10, r7)
			r10 = (r9 * K[30])
			r9 = fma(r6, K[18], r5)
			r5 = fma(r11, K[24], r12)
			r12 = (r8 + 1.0)
			r8 = fma(r6, K[21], r10)
			r10 = fma(r11, K[16], r9)
			r9 = fma(K[20], r12, r5)
			r5 = fma(r11, K[28], r8)
			r11 = fma(K[15], r12, r10)
			r10 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r6 = (r9 * W[9][1])
			r7 = (r9 * W[8][1])
			r9 = fma(K[10], r12, r5)
			r12 = fma(r11, W[11][2], r10)
			r10 = fma(r11, W[10][2], r8)
			r8 = fma(r11, W[9][2], r6)
			r6 = fma(r11, W[8][2], r7)
			r7 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[10][3], r10)
			r10 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r6)
			r6 = (r7 + W[11][4])
			r7 = (r12 + W[10][4])
			r12 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r2 = r10
			r4 = r12
			r1 = r7
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

