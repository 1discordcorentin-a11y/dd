-- oink.industries
-- lua source: lua/zarev/vp/za0242/ew0242_crunch__splash_glow_r.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.EmtMat0Attr[1]
			r3 = A.EmtMat0Attr[2]
			r4 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[1]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.RandomAttr[1]
			r12 = (r3 * r3)
			r13 = (r2 * r2)
			r14 = (r4 * r4)
			r15 = fma(r6, r6, r12)
			r12 = fma(r5, r5, r13)
			r13 = fma(r7, r7, r14)
			r14 = fma(r9, r9, r15)
			r15 = fma(r8, r8, r12)
			r12 = sqrt(r14)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r17 = sqrt(r16)
			r18 = (r12 > 0.0)
			r12 = (r13 > 0.0)
			r13 = (r1 + D[2][4])
			r19 = (r17 > 0.0)
			r17 = r16
			if r18 then
				r20 = rsq(r14)
				r14 = r20
			else
				r14 = 0
			end
			r20 = r14
			if r12 then
				r21 = rsq(r15)
				r15 = r21
			else
				r15 = 0
			end
			r21 = r15
			if r19 then
				r22 = rsq(r16)
				r17 = r22
			end
			r22 = r17
			r16 = (r13 * (-0.41503749927884381))
			r23 = exp2(r16)
			r24 = fma((-3.4760594464519032), r23, 3.4760594464519032)
			r23 = (0.0 - r24)
			r24 = (r13 + r23)
			r23 = (r24 * 4)
			r24 = (r23 * 0)
			r23 = (r24 * 0)
			r25 = (r24 * (-1))
			r26 = (r24 * 0)
			r24 = r16
			r16 = (r13 * (-0.41503749927884381))
			r13 = exp2(r16)
			r16 = fma(r13, (-4), 4)
			r27 = r13
			r13 = A.RandomAttr[2]
			if r18 then
				r28 = (r14 * r6)
				r29 = r28
			else
				r29 = 0
			end
			r28 = A.RandomAttr[3]
			r30 = r29
			if r19 then
				r29 = (r17 * r7)
				r31 = r29
			else
				r31 = 0
			end
			r29 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = r31
			if (not r18) then
				r30 = 0
			end
			if (not r19) then
				r34 = 0
			end
			if r12 then
				r31 = (r15 * r5)
				r35 = r31
			else
				r35 = 0
			end
			r31 = r35
			if (not r12) then
				r31 = 0
			end
			if r19 then
				r35 = (r17 * r4)
				r36 = r35
			else
				r36 = 4
			end
			r35 = r36
			if (not r19) then
				r35 = 0
			end
			r36 = (r25 * r30)
			r37 = (r25 * r34)
			if r12 then
				r38 = (r15 * r2)
				r27 = r38
			end
			r38 = r27
			if r18 then
				r27 = (r14 * r3)
				r24 = r27
			end
			r27 = r24
			if (not r12) then
				r38 = 0
			end
			if (not r18) then
				r27 = 0
			end
			r24 = (r25 * r31)
			r25 = fma(r23, r35, r37)
			if r12 then
				r37 = (r15 * r8)
				r21 = r37
			end
			r37 = r21
			if r18 then
				r21 = (r14 * r9)
				r20 = r21
			end
			r21 = r20
			if r19 then
				r20 = (r17 * r10)
				r22 = r20
			end
			r20 = fma(r23, r27, r36)
			r36 = fma(r23, r38, r24)
			r24 = r22
			if (not r12) then
				r37 = 0
			end
			if (not r18) then
				r21 = 0
			end
			if (not r19) then
				r24 = 0
			end
			r19 = (r1 * (-0.41503749927884381))
			r18 = exp2(r19)
			r19 = fma((-3.4760594464519032), r18, 3.4760594464519032)
			r18 = (0.0 - r19)
			r19 = (r1 + r18)
			r18 = (r19 * 4)
			r19 = (r18 * 0)
			r18 = (r19 * 0)
			r12 = (r19 * (-1))
			r22 = (r19 * 0)
			r19 = (r12 * r30)
			r30 = (r12 * r31)
			r31 = (r12 * r34)
			r12 = fma(r26, r21, r20)
			r20 = fma(r26, r37, r36)
			r36 = fma(r26, r24, r25)
			r25 = fma(r18, r27, r19)
			r27 = (r13 * 2.0)
			r19 = (r28 * 2.0)
			r26 = floor(r27)
			r27 = (r11 * 2.0)
			r34 = floor(r19)
			r19 = (r1 < 0.0010000000474974513)
			r23 = floor(r27)
			r27 = fma(r18, r38, r30)
			r38 = fma(r18, r35, r31)
			r18 = fma(r16, r29, r20)
			r20 = fma(r16, r32, r12)
			r12 = fma(r22, r21, r25)
			r25 = fma(r16, r33, r36)
			r36 = fma(r22, r37, r27)
			r37 = fma(r22, r24, r38)
			r38 = (r1 * (-0.41503749927884381))
			r22 = exp2(r38)
			r38 = fma(r22, (-4), 4)
			r22 = fma(r38, r32, r12)
			r12 = fma(r38, r33, r37)
			r37 = fma(r38, r29, r36)
			r38 = r37
			r37 = r22
			r22 = r12
			if r19 then
				r19 = (r29 * r29)
				r12 = fma(r32, r32, r19)
				r19 = fma(r33, r33, r12)
				r12 = rsq(r19)
				r19 = (r12 * r29)
				r29 = (r12 * r32)
				r32 = (r12 * r33)
				r12 = fma(r19, (-0.0010000000474974513), r18)
				r19 = fma(r29, (-0.0010000000474974513), r20)
				r29 = fma(r32, (-0.0010000000474974513), r25)
				r38 = r12
				r37 = r19
				r22 = r29
			end
			r29 = (0.0 - r38)
			r38 = (r18 + r29)
			r29 = (0.0 - r37)
			r37 = (r20 + r29)
			r29 = (0.0 - r22)
			r22 = (r25 + r29)
			r29 = (r34 < 0.0)
			r19 = (r29 and 1.0 or 0.0)
			r29 = (r34 > 0.0)
			r34 = (r29 and 1.0 or 0.0)
			r29 = (r38 * r2)
			r12 = (r38 * r5)
			r32 = (r11 + r28)
			r33 = (r26 < 0.0)
			r36 = (r33 and 1.0 or 0.0)
			r33 = (r26 > 0.0)
			r26 = (r33 and 1.0 or 0.0)
			r33 = fma(r37, r3, r29)
			r29 = (0.0 - r19)
			r19 = (r29 + r34)
			r29 = (r38 * r8)
			r38 = fma(r37, r6, r12)
			r12 = fma(r32, 0.5, (-0.5))
			r32 = (0.0 - r36)
			r36 = (r32 + r26)
			r26 = fma(r22, r4, r33)
			r33 = (r23 < 0.0)
			r32 = (r33 and 1.0 or 0.0)
			r33 = fma(r37, r9, r29)
			r37 = fma(r22, r7, r38)
			r38 = (r23 > 0.0)
			r23 = (r38 and 1.0 or 0.0)
			r38 = (0.0 + r26)
			r26 = fma(r22, r10, r33)
			r22 = (0.0 + r37)
			r37 = (r13 + r28)
			r33 = (0.0 - r32)
			r32 = (r33 + r23)
			r23 = (r38 * r38)
			r33 = (0.0 + r26)
			r26 = (r36 * 0)
			r36 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r24 = (r11 + r13)
			r27 = fma(r37, 0.5, (-0.5))
			r37 = fma(r22, r22, r23)
			r23 = fma(r24, 0.5, (-0.5))
			r24 = r38
			r38 = r22
			r22 = r33
			r16 = (r12 * 0)
			r12 = fma(r33, r33, r37)
			r37 = (r27 * 0)
			r27 = sqrt(r12)
			r12 = (r23 * 0)
			r23 = A.ScaleAttr[1]
			r33 = A.ScaleAttr[2]
			r21 = A.ScaleAttr[3]
			r35 = (r32 * 0)
			r32 = (r19 * 1)
			r19 = fma(r37, 2.0, 0)
			r37 = fma(r12, 2.0, 0)
			r12 = (r35 * r34)
			r31 = (r27 < 0.0010000000474974513)
			r27 = fma(r16, 2.0, 0)
			r16 = (r37 * r26)
			r30 = (r19 * r32)
			r17 = fma(r12, (-2.0), r34)
			r12 = fma(r16, (-2.0), r37)
			r16 = fma(r30, (-2.0), r19)
			r19 = (r27 * r35)
			r35 = (r26 * r36)
			if r31 then
				r31 = (r18 * r8)
				r26 = (r18 * r5)
				r30 = (r18 * r2)
				r37 = fma(r20, r9, r31)
				r31 = fma(r20, r6, r26)
				r26 = fma(r20, r3, r30)
				r30 = fma(r25, r10, r37)
				r37 = fma(r25, r7, r31)
				r31 = fma(r25, r4, r26)
				r26 = (0.0 + r30)
				r30 = (0.0 + r37)
				r37 = (0.0 + r31)
				r24 = r37
				r38 = r30
				r22 = r26
			end
			r26 = (r24 * r24)
			r30 = (r28 + (-0.5))
			r28 = (r32 * r29)
			r32 = mn(0.0, r11)
			r37 = fma(r19, (-2.0), r27)
			r27 = fma(r35, (-2.0), r36)
			r36 = fma(r38, r38, r26)
			r26 = A.ScaleAttr[4]
			r35 = fma(r30, 0, r17)
			r30 = fma(r28, (-2.0), r29)
			r28 = (r13 + (-0.5))
			r13 = (r11 + (-0.5))
			r11 = (r33 * 1)
			r33 = fma(r22, r22, r36)
			r36 = (r32 + (-0.0))
			r32 = clamp(r36, 0.0, 1.0)
			r36 = rsq(r33)
			r33 = fma(r28, 0, r30)
			r30 = fma(r13, 0, r27)
			K[16] = (r11 * D[3][3])
			r11 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = fma(r37, r1, r35)
			r37 = (r21 * 1)
			r21 = (r32 + r23)
			r23 = fma(r16, r1, r33)
			r16 = fma(r12, r1, r30)
			K[18] = (r37 * D[3][4])
			r37 = (r21 * 1)
			r21 = (r36 * r38)
			r38 = (r36 * r24)
			r24 = sin(r16)
			r12 = cos(r16)
			K[15] = (r37 * D[3][2])
			r37 = cos(r23)
			r16 = (r36 * r22)
			r22 = cos(r28)
			r36 = (0.0 - W[16][3])
			r30 = (r21 * r36)
			r36 = sin(r23)
			r23 = sin(r28)
			r28 = (0.0 - W[16][1])
			r1 = (r16 * r28)
			r28 = (0.0 - W[16][2])
			r33 = (0.0 - r30)
			r30 = fma(r16, r28, r33)
			r33 = fma(r18, r26, r11)
			r11 = (0.0 - W[16][2])
			r18 = (r38 * r11)
			r11 = fma(r20, r26, r13)
			r13 = fma(r25, r26, r27)
			r27 = (0.0 - W[16][3])
			r25 = (0.0 - r1)
			r1 = fma(r38, r27, r25)
			r25 = (r30 * r30)
			r27 = (r37 * r12)
			r26 = (0.0 - W[16][1])
			r20 = (0.0 - r18)
			r18 = fma(r21, r26, r20)
			r26 = (r12 * r36)
			r20 = (r12 * r22)
			r12 = (r33 * r2)
			r2 = fma(r1, r1, r25)
			r25 = (r33 * r5)
			r5 = (r33 * r8)
			r8 = (r36 * r24)
			r33 = (r37 * r22)
			r28 = (r22 * r24)
			r32 = fma(r18, r18, r2)
			r2 = fma(r11, r6, r25)
			r6 = rsq(r32)
			r32 = fma(r11, r9, r5)
			r5 = fma(r23, r27, r8)
			r9 = (r38 * r20)
			r25 = (r22 * r36)
			r22 = fma(r11, r3, r12)
			r12 = fma(r13, r7, r2)
			r7 = (r37 * r24)
			r37 = (r21 * r20)
			r24 = (r16 * r20)
			r20 = (r16 * r5)
			r2 = (r21 * r5)
			r3 = (r38 * r5)
			r5 = (r30 * r6)
			r30 = (r18 * r6)
			r18 = (r1 * r6)
			r1 = (0.0 - r26)
			r6 = fma(r23, r7, r1)
			r1 = (0.0 - r7)
			r7 = fma(r23, r26, r1)
			r26 = fma(r23, r8, r27)
			r27 = (0.0 - r23)
			r8 = fma(r5, r27, r9)
			r27 = (r21 * r30)
			r9 = (0.0 - r23)
			r1 = fma(r18, r9, r37)
			r9 = (0.0 - r23)
			r23 = fma(r30, r9, r24)
			r24 = fma(r30, r33, r20)
			r20 = fma(r18, r33, r2)
			r2 = fma(r5, r33, r3)
			r3 = A.EmtMat0Attr[4]
			r33 = (r16 * r5)
			r9 = (0.0 - r27)
			r27 = fma(r16, r18, r9)
			r9 = A.EmtMat1Attr[4]
			r37 = (r38 * r18)
			r11 = (r38 * r7)
			r36 = (0.0 - r33)
			r33 = fma(r38, r30, r36)
			r36 = A.EmtMat2Attr[4]
			r38 = (r16 * r7)
			K[14] = fma(r27, r28, r8)
			r8 = (r21 * r7)
			r7 = (0.0 - r37)
			r37 = fma(r21, r5, r7)
			r21 = fma(r5, r25, r11)
			K[21] = fma(r33, r28, r1)
			K[17] = fma(r27, r6, r2)
			r2 = fma(r13, r4, r22)
			r4 = fma(r18, r25, r8)
			K[19] = fma(r37, r28, r23)
			K[13] = fma(r27, r26, r21)
			K[20] = fma(r33, r6, r20)
			K[7] = fma(r37, r6, r24)
			r6 = fma(r30, r25, r38)
			K[8] = fma(r33, r26, r4)
			K[9] = (r2 + r3)
			r2 = fma(r13, r10, r32)
			K[10] = fma(r37, r26, r6)
			K[11] = (r12 + r9)
			K[12] = (r2 + r36)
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
			r5 = fma(0.5, 0.10000000149011612, r6)
			r6 = (K[16] * r5)
			r5 = (K[18] * r7)
			r7 = (K[15] * r8)
			r8 = (r6 * K[14])
			r9 = (r6 * K[21])
			r10 = fma(K[17], r7, r8)
			r8 = (r6 * K[19])
			r6 = fma(K[20], r7, r9)
			r9 = fma(K[13], r5, r10)
			r10 = fma(K[7], r7, r8)
			r7 = fma(K[8], r5, r6)
			r6 = (K[9] + r9)
			r9 = fma(K[10], r5, r10)
			r5 = (K[11] + r7)
			r7 = (0.0 + r6)
			r6 = (K[12] + r9)
			r9 = (0.0 + r5)
			r5 = (r7 * W[0][1])
			r10 = (r7 * W[1][1])
			r8 = (r7 * W[2][1])
			r11 = (0.0 + r6)
			r6 = (r7 * W[9][1])
			r12 = fma(r9, W[0][2], r5)
			r5 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r8)
			r8 = (r7 * W[3][1])
			r13 = fma(r9, W[9][2], r6)
			r6 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r5)
			r5 = fma(r11, W[2][3], r10)
			r10 = fma(r9, W[3][2], r8)
			r8 = fma(r11, W[9][3], r13)
			r13 = (r6 + W[0][4])
			r6 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = fma(r11, W[3][3], r10)
			r10 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + (-0.10000000149011612))
			r12 = (r5 + W[3][4])
			r5 = fma(r6, W[7][2], r10)
			r10 = fma(r6, W[6][2], r14)
			r14 = fma(r13, W[7][3], r5)
			r5 = (r7 * W[11][1])
			r6 = (r7 * W[8][1])
			r7 = fma(r13, W[6][3], r10)
			r10 = fma(r12, W[7][4], r14)
			r14 = fma(r9, W[11][2], r5)
			r5 = (1.0 / r10)
			r10 = fma(r9, W[8][2], r6)
			r9 = fma(r12, W[6][4], r7)
			r12 = fma(r11, W[11][3], r14)
			r14 = fma(r11, W[8][3], r10)
			r11 = (r8 + W[9][4])
			r8 = (r12 + W[11][4])
			r12 = (r9 * r5)
			r9 = (r14 + W[8][4])
			r14 = (r12 * r8)
			r2 = r9
			r3 = r11
			r1 = r14
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

