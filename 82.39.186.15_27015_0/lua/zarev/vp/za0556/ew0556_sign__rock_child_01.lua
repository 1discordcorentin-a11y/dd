-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__rock_child_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r12 = A.RandomAttr[1]
			r13 = (r5 * r5)
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = fma(r8, r8, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r11, r11, r16)
			r16 = fma(r9, r9, r13)
			r13 = sqrt(r15)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r14 = A.ScaleAttr[1]
			r22 = (r19 > 0.0)
			r19 = r16
			r23 = r13
			if r20 then
				r13 = rsq(r15)
				r15 = r13
			else
				r15 = 0
			end
			r13 = r15
			if (not r20) then
				r13 = 0
			end
			K[22] = r13
			if r21 then
				r15 = rsq(r16)
				r19 = r15
			end
			if r22 then
				r15 = rsq(r17)
				r23 = r15
			end
			if r20 then
				r15 = (r13 * r5)
				K[24] = r15
			else
				K[24] = 0
			end
			if r20 then
				r15 = (r13 * r8)
				K[16] = r15
			else
				K[16] = 0
			end
			r15 = (r18 + r14)
			if r21 then
				r14 = (r19 * r4)
				K[8] = r14
			else
				K[8] = 0
			end
			if r21 then
				r14 = (r19 * r6)
				K[23] = r14
			else
				K[23] = 0
			end
			if r21 then
				r21 = (r19 * r9)
				K[15] = r21
			else
				K[15] = 0
			end
			if r22 then
				r21 = (r23 * r2)
				K[28] = r21
			else
				K[28] = 0
			end
			if r22 then
				r21 = (r23 * r7)
				K[26] = r21
			else
				K[26] = 0
			end
			if r22 then
				r22 = (r23 * r10)
				K[10] = r22
			else
				K[10] = 0
			end
			if r20 then
				r20 = (r13 * r11)
				K[22] = r20
			end
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[3]
			r13 = A.RandomAttr[2]
			r22 = (r12 + r20)
			r23 = (r12 + r13)
			r21 = (r13 + r20)
			r19 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = fma(r21, 0.5, (-0.5))
			r21 = (r13 * 2.0)
			r14 = floor(r21)
			r21 = (r12 * 2.0)
			r18 = floor(r21)
			r21 = (r20 * 2.0)
			r17 = floor(r21)
			r21 = (r3 + 0)
			r16 = (r18 < 0.0)
			r24 = (r16 and 1.0 or 0.0)
			r16 = (r18 > 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r14 < 0.0)
			r25 = (r16 and 1.0 or 0.0)
			r16 = (r14 > 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r24)
			r24 = (r16 + r18)
			r18 = (r17 < 0.0)
			r16 = (r18 and 1.0 or 0.0)
			r18 = (r17 > 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = fma(r21, 2.0000001241763461, 0.51999998092651367)
			r26 = fma(r21, 2.0000001241763461, 0.51999998092651367)
			r27 = fma(r21, 2.0000001241763461, 0.51999998092651367)
			r21 = (0.0 - r25)
			r25 = (r21 + r14)
			r14 = (0.0 - r16)
			r16 = (r14 + r17)
			r17 = (r3 >= 0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.23999999463558197)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (r19 * 0)
			r19 = fma(r14, (-0.51999998092651367), 0.51999998092651367)
			r21 = fma(r14, (-0.51999998092651367), 0.51999998092651367)
			r28 = (r22 * 0)
			r22 = (r23 * 0)
			r23 = fma(r14, (-0.51999998092651367), 0.51999998092651367)
			r29 = (0.0 - r3)
			r30 = fma(r14, r29, r14)
			r29 = fma(r17, 2.0, 0)
			r17 = fma(r28, 2.0, 0)
			r28 = fma(r22, 2.0, 0)
			r22 = fma(r18, r30, r21)
			r18 = fma(r26, r30, r19)
			r26 = fma(r27, r30, r23)
			r30 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r19 = (r16 * 1)
			r16 = (r24 * 1)
			r24 = A.ScaleAttr[2]
			r21 = fma(r3, 1, r18)
			r18 = fma(r3, 1, r22)
			r22 = A.ScaleAttr[3]
			r14 = (r25 * 1)
			r25 = fma(r3, 1, r26)
			r26 = (r15 * r21)
			r21 = (r17 * r14)
			r15 = (r1 + D[2][4])
			r3 = fma(r21, (-2.0), r17)
			r21 = (r28 * r19)
			r17 = (r19 * r27)
			r19 = (r29 * r16)
			r31 = (r16 * r23)
			r16 = (r14 * r30)
			r14 = fma(r17, (-2.0), r27)
			r17 = fma(r21, (-2.0), r28)
			r21 = (r15 * r15)
			r28 = fma(r16, (-2.0), r30)
			r30 = fma(r31, (-2.0), r23)
			r23 = (r21 * 0)
			r21 = fma(r19, (-2.0), r29)
			r19 = (r18 * r24)
			r18 = (r23 * 0.5)
			r24 = (r18 * (-1))
			r18 = (r23 * 0.5)
			r29 = (r18 * 0)
			r18 = (r25 * r22)
			r25 = (r20 + (-0.5))
			r20 = (r13 + (-0.5))
			r13 = (r23 * 0.5)
			r23 = (r13 * 0)
			r13 = fma(r20, 6.2831854820251465, r14)
			r14 = (r12 + (-0.5))
			r12 = (r24 * K[26])
			r20 = (r24 * K[16])
			r22 = (r24 * K[23])
			r24 = fma(r25, 6.2831854820251465, r30)
			r25 = fma(r23, K[28], r12)
			r12 = fma(r23, K[24], r20)
			r20 = fma(r14, 6.2831854820251465, r28)
			r14 = fma(r23, K[8], r22)
			K[17] = (r18 * D[3][4])
			r18 = fma(r3, r1, r20)
			r3 = fma(r21, r1, r24)
			r21 = fma(r17, r1, r13)
			r17 = A.ScaleAttr[4]
			r13 = fma(r29, K[10], r25)
			r25 = fma(r29, K[15], r14)
			r14 = fma(r29, K[22], r12)
			r29 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r24 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			K[21] = (r26 * D[3][2])
			K[11] = (r19 * D[3][3])
			r19 = fma(r15, r24, r25)
			r24 = fma(r15, r20, r13)
			r20 = fma(r15, r22, r14)
			r14 = sin(r3)
			r15 = fma(r19, r17, r29)
			r29 = cos(r3)
			r3 = cos(r21)
			r19 = sin(r21)
			r21 = fma(r24, r17, r12)
			r12 = cos(r18)
			r24 = fma(r20, r17, r1)
			K[25] = sin(r18)
			r18 = (r15 * r9)
			r9 = (r15 * r6)
			r6 = (r15 * r4)
			r15 = (r3 * r14)
			r4 = (r29 * r19)
			r17 = (r29 * r3)
			r1 = (r12 * r3)
			r3 = (r19 * r14)
			r20 = fma(r21, r10, r18)
			r18 = A.EmtMat1Attr[4]
			r10 = fma(r21, r2, r6)
			r6 = A.EmtMat2Attr[4]
			r2 = (0.0 - r15)
			K[19] = fma(K[25], r4, r2)
			r2 = (r12 * r19)
			K[20] = (r12 * r29)
			r29 = fma(r21, r7, r9)
			K[27] = fma(K[25], r17, r3)
			r21 = fma(r24, r11, r20)
			K[29] = fma(K[25], r3, r17)
			r3 = (0.0 - r4)
			K[30] = fma(K[25], r15, r3)
			K[7] = (r12 * r14)
			r14 = A.EmtMat0Attr[4]
			r12 = fma(r24, r8, r29)
			r29 = fma(r24, r5, r10)
			K[9] = (0.0 - r2)
			K[12] = (r12 + r18)
			K[13] = (r21 + r6)
			K[14] = (0.0 - r1)
			K[18] = (r29 + r14)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r7)
			r7 = (K[21] * r8)
			r8 = (K[11] * r5)
			r5 = (K[19] * r6)
			r9 = (K[20] * r6)
			r10 = fma(r7, K[29], r5)
			r5 = fma(K[7], r7, r9)
			r9 = (0.0 * r6)
			r11 = (K[27] * r6)
			r6 = fma(r8, K[9], r10)
			r10 = fma(0.0, r7, r9)
			r9 = fma(K[30], r7, r11)
			r7 = fma(K[25], r8, r5)
			r5 = (0.0 + r6)
			r6 = fma(r8, K[14], r9)
			r9 = (0.0 + r7)
			r7 = (r5 * K[8])
			r11 = (r5 * K[23])
			r12 = (r5 * K[15])
			r5 = (0.0 - r8)
			r8 = fma(0.0, r5, r10)
			r10 = fma(r9, K[28], r7)
			r7 = (0.0 + r6)
			r6 = fma(r9, K[26], r11)
			r11 = fma(r9, K[10], r12)
			r9 = fma(r7, K[24], r10)
			r10 = (r8 + 1.0)
			r8 = fma(r7, K[16], r6)
			r6 = fma(r7, K[22], r11)
			r11 = fma(K[18], r10, r9)
			r9 = fma(K[12], r10, r8)
			r8 = fma(K[13], r10, r6)
			r10 = (r11 * W[11][1])
			r6 = (r11 * W[10][1])
			r7 = (r11 * W[9][1])
			r12 = (r11 * W[8][1])
			r11 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[9][2], r7)
			r7 = fma(r9, W[8][2], r12)
			r9 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r7)
			r8 = (r9 + W[11][4])
			r9 = (r11 + W[10][4])
			r11 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r2 = r10
			r4 = r11
			r1 = r9
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

