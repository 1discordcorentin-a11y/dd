-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__splash_glow_r.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r12 = A.RandomAttr[2]
			r13 = (r3 * r3)
			r14 = (r2 * r2)
			r15 = (r4 * r4)
			r16 = fma(r6, r6, r13)
			r13 = fma(r5, r5, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r8, r8, r13)
			r13 = sqrt(r15)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = sqrt(r17)
			r19 = r15
			r20 = (r13 > 0.0)
			r13 = (r1 + D[2][4])
			r21 = (r14 > 0.0)
			r14 = (r18 > 0.0)
			if r20 then
				r18 = rsq(r15)
				r19 = r18
			end
			r18 = r19
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if r14 then
				r22 = rsq(r17)
				r17 = r22
			else
				r17 = 0
			end
			r22 = (r13 * (-0.41503749927884381))
			r23 = exp2(r22)
			r22 = fma((-3.4760594464519032), r23, 3.4760594464519032)
			r23 = (0.0 - r22)
			r22 = (r13 + r23)
			r23 = (r22 * 4)
			r22 = (r23 * 0)
			r23 = (r22 * 0)
			r24 = (r22 * (-1))
			r25 = (r22 * 0)
			r22 = (r13 * (-0.41503749927884381))
			r13 = exp2(r22)
			r22 = fma(r13, (-4), 4)
			r13 = A.RandomAttr[3]
			if r20 then
				r26 = (r19 * r6)
				r27 = r26
			else
				r27 = 0
			end
			r26 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r30 = r27
			if r14 then
				r27 = (r17 * r7)
				r31 = r27
			else
				r31 = 0
			end
			r27 = r31
			if (not r20) then
				r30 = 0
			end
			if (not r14) then
				r27 = 0
			end
			if r21 then
				r31 = (r16 * r5)
				r32 = r31
			else
				r32 = 0
			end
			r31 = r32
			if (not r21) then
				r31 = 0
			end
			if r21 then
				r32 = (r16 * r2)
				r33 = r32
			else
				r33 = 0
			end
			r32 = r33
			if r20 then
				r33 = (r19 * r3)
				r34 = r33
			else
				r34 = 0
			end
			r33 = (r24 * r30)
			r35 = (r24 * r27)
			r36 = r34
			if r14 then
				r34 = (r17 * r4)
				r37 = r34
			else
				r37 = 4
			end
			r34 = r37
			if (not r21) then
				r32 = 0
			end
			if (not r20) then
				r36 = 0
			end
			if (not r14) then
				r34 = 0
			end
			r37 = (r24 * r31)
			if r20 then
				r24 = (r19 * r9)
				r19 = r24
			else
				r19 = 0
			end
			r24 = r19
			if r14 then
				r19 = (r17 * r10)
				r18 = r19
			end
			r19 = r18
			if r21 then
				r18 = (r16 * r8)
				r15 = r18
			end
			r18 = fma(r23, r36, r33)
			r33 = fma(r23, r34, r35)
			r35 = fma(r23, r32, r37)
			r37 = r15
			if (not r21) then
				r37 = 0
			end
			if (not r20) then
				r24 = 0
			end
			if (not r14) then
				r19 = 0
			end
			r14 = (r1 * (-0.41503749927884381))
			r20 = exp2(r14)
			r14 = fma((-3.4760594464519032), r20, 3.4760594464519032)
			r20 = (0.0 - r14)
			r14 = (r1 + r20)
			r20 = (r14 * 4)
			r14 = (r20 * 0)
			r20 = (r14 * 0)
			r21 = (r14 * (-1))
			r15 = (r14 * 0)
			r14 = (r21 * r30)
			r30 = (r21 * r31)
			r31 = (r21 * r27)
			r27 = fma(r25, r24, r18)
			r18 = fma(r25, r37, r35)
			r35 = (r1 < 0.0010000000474974513)
			r21 = fma(r20, r36, r14)
			r36 = fma(r20, r32, r30)
			r32 = fma(r25, r19, r33)
			r25 = fma(r20, r34, r31)
			r20 = fma(r22, r26, r18)
			r18 = fma(r22, r28, r27)
			r27 = fma(r15, r24, r21)
			r24 = fma(r15, r37, r36)
			r36 = fma(r22, r29, r32)
			r22 = fma(r15, r19, r25)
			r19 = (r1 * (-0.41503749927884381))
			r15 = exp2(r19)
			r19 = fma(r15, (-4), 4)
			r15 = fma(r19, r28, r27)
			r27 = fma(r19, r29, r22)
			r22 = fma(r19, r26, r24)
			r24 = r22
			r22 = r15
			r15 = r27
			if r35 then
				r35 = (r26 * r26)
				r27 = fma(r28, r28, r35)
				r35 = fma(r29, r29, r27)
				r27 = rsq(r35)
				r35 = (r27 * r26)
				r26 = (r27 * r28)
				r28 = (r27 * r29)
				r27 = fma(r35, (-0.0010000000474974513), r20)
				r35 = fma(r26, (-0.0010000000474974513), r18)
				r26 = fma(r28, (-0.0010000000474974513), r36)
				r24 = r27
				r22 = r35
				r15 = r26
			end
			r26 = (r12 * 2.0)
			r35 = (0.0 - r24)
			r24 = (r20 + r35)
			r35 = floor(r26)
			r26 = (r11 + r12)
			r27 = (r12 + r13)
			r28 = (r11 + r13)
			r29 = (0.0 - r22)
			r22 = (r18 + r29)
			r29 = (r13 * 2.0)
			r19 = (r24 * r2)
			r25 = floor(r29)
			r29 = fma(r26, 0.5, (-0.5))
			r26 = fma(r27, 0.5, (-0.5))
			r27 = fma(r28, 0.5, (-0.5))
			r28 = (r24 * r5)
			r32 = (r35 < 0.0)
			r37 = (r32 and 1.0 or 0.0)
			r32 = (r11 * 2.0)
			r21 = (r35 > 0.0)
			r35 = (r21 and 1.0 or 0.0)
			r21 = floor(r32)
			r32 = (0.0 - r15)
			r15 = (r36 + r32)
			r32 = fma(r22, r3, r19)
			r19 = (r24 * r8)
			r24 = fma(r22, r6, r28)
			r28 = (0.0 - r37)
			r37 = (r28 + r35)
			r35 = fma(r15, r4, r32)
			r32 = fma(r22, r9, r19)
			r22 = fma(r15, r7, r24)
			r24 = (r29 * 0)
			r29 = (r21 < 0.0)
			r19 = (r29 and 1.0 or 0.0)
			r29 = (0.0 + r35)
			r35 = A.ScaleAttr[1]
			r28 = A.ScaleAttr[2]
			r34 = A.ScaleAttr[3]
			r31 = (r21 > 0.0)
			r21 = (r31 and 1.0 or 0.0)
			r31 = fma(r15, r10, r32)
			r32 = (0.0 + r22)
			r22 = (r37 * 0)
			r37 = (r25 < 0.0)
			r15 = (r37 and 1.0 or 0.0)
			r37 = (r29 * r29)
			r33 = (0.0 - r19)
			r19 = (r33 + r21)
			r21 = (0.0 + r31)
			r31 = (r25 > 0.0)
			r25 = (r31 and 1.0 or 0.0)
			r31 = r29
			r29 = r32
			r33 = r21
			r30 = fma(r32, r32, r37)
			r37 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r23 = (0.0 - r15)
			r15 = (r23 + r25)
			r25 = mn(0.0, r11)
			r23 = (r26 * 0)
			r26 = fma(r21, r21, r30)
			r21 = (r27 * 0)
			r27 = sqrt(r26)
			r26 = (r25 + (-0.0))
			r25 = clamp(r26, 0.0, 1.0)
			r26 = fma(r24, 2.0, 0)
			r24 = (r15 * 1)
			r15 = fma(r23, 2.0, 0)
			r23 = (r25 + r35)
			r35 = fma(r21, 2.0, 0)
			r21 = (0 * r19)
			r19 = (r26 * r22)
			r25 = (r15 * r24)
			r30 = (r34 * 1)
			r34 = (r28 * 1)
			r28 = (r27 < 0.0010000000474974513)
			r27 = fma(r19, (-2.0), r26)
			r26 = fma(r25, (-2.0), r15)
			r25 = (r22 * r37)
			r22 = (r35 * r21)
			if r28 then
				r28 = (r20 * r8)
				r15 = (r20 * r5)
				r19 = (r20 * r2)
				r16 = fma(r18, r9, r28)
				r28 = fma(r18, r6, r15)
				r15 = fma(r18, r3, r19)
				r19 = fma(r36, r10, r16)
				r16 = fma(r36, r7, r28)
				r28 = fma(r36, r4, r15)
				r15 = (0.0 + r19)
				r19 = (0.0 + r16)
				r16 = (0.0 + r28)
				r31 = r16
				r29 = r19
				r33 = r15
			end
			r15 = (r31 * r31)
			r19 = A.ScaleAttr[4]
			r16 = fma(r25, (-2.0), r37)
			r25 = (r24 * r32)
			r24 = fma(r22, (-2.0), r35)
			r35 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r28 = (r21 * r14)
			r21 = fma(r29, r29, r15)
			r15 = (r13 + (-0.5))
			r13 = fma(r25, (-2.0), r32)
			r25 = (r11 + (-0.5))
			r11 = (r23 * 1)
			r23 = fma(r28, (-2.0), r14)
			r28 = fma(r33, r33, r21)
			r21 = (r12 + (-0.5))
			r12 = rsq(r28)
			r28 = fma(r25, 0, r16)
			K[20] = (r34 * D[3][3])
			r34 = fma(r15, 0, r23)
			K[10] = (r30 * D[3][4])
			K[9] = (r11 * D[3][2])
			r11 = fma(r21, 0, r13)
			r21 = fma(r27, r1, r28)
			r27 = fma(r24, r1, r34)
			r34 = fma(r26, r1, r11)
			r11 = (r12 * r29)
			r29 = fma(r20, r19, r35)
			r35 = (r12 * r33)
			r33 = (r12 * r31)
			r12 = fma(r36, r19, r37)
			r36 = (0.0 - W[16][3])
			r37 = (r11 * r36)
			r36 = sin(r34)
			r31 = (0.0 - W[16][1])
			r20 = (r35 * r31)
			r31 = cos(r27)
			r26 = fma(r18, r19, r22)
			r19 = cos(r34)
			r34 = (0.0 - W[16][2])
			r18 = (0.0 - r37)
			r37 = fma(r35, r34, r18)
			r18 = sin(r21)
			r34 = (r29 * r2)
			r2 = cos(r21)
			r21 = (0.0 - W[16][2])
			r22 = (r33 * r21)
			r21 = (0.0 - W[16][3])
			r1 = (0.0 - r20)
			r20 = fma(r33, r21, r1)
			r1 = A.EmtMat0Attr[4]
			r21 = (r37 * r37)
			r24 = fma(r26, r3, r34)
			r3 = sin(r27)
			r27 = (0.0 - W[16][1])
			r34 = (0.0 - r22)
			r22 = fma(r11, r27, r34)
			r27 = (r19 * r31)
			r34 = fma(r20, r20, r21)
			r21 = (r19 * r18)
			r28 = (r36 * r18)
			r13 = (r31 * r18)
			r18 = (r19 * r2)
			r19 = (r29 * r5)
			r5 = fma(r22, r22, r34)
			r34 = (r2 * r31)
			r30 = rsq(r5)
			r5 = (r29 * r8)
			r29 = (r2 * r36)
			r2 = (r31 * r36)
			r31 = fma(r26, r6, r19)
			r6 = fma(r3, r18, r28)
			r19 = fma(r3, r28, r18)
			r18 = fma(r26, r9, r5)
			r5 = fma(r12, r4, r24)
			r4 = (0.0 - r21)
			r24 = fma(r3, r29, r4)
			r4 = (0.0 - r29)
			r29 = fma(r3, r21, r4)
			r21 = (r11 * r6)
			r4 = fma(r12, r7, r31)
			r7 = (r20 * r30)
			r20 = (r37 * r30)
			r37 = (r33 * r34)
			r31 = (r22 * r30)
			r22 = (r11 * r34)
			K[13] = (r5 + r1)
			r1 = (r35 * r34)
			r34 = (r35 * r6)
			r5 = (0.0 - r3)
			r30 = fma(r20, r5, r37)
			r5 = (r11 * r31)
			r37 = (0.0 - r3)
			r26 = fma(r7, r37, r22)
			r22 = (r35 * r20)
			r37 = (r33 * r6)
			r6 = (0.0 - r3)
			r3 = fma(r31, r6, r1)
			r1 = (r33 * r24)
			r6 = (0.0 - r5)
			r5 = fma(r35, r7, r6)
			r6 = (r33 * r7)
			r9 = (0.0 - r22)
			r22 = fma(r33, r31, r9)
			r9 = A.EmtMat1Attr[4]
			r33 = fma(r20, r27, r37)
			r37 = (r35 * r24)
			r35 = fma(r31, r27, r34)
			K[12] = fma(r5, r13, r30)
			r30 = fma(r7, r27, r21)
			r27 = A.EmtMat2Attr[4]
			r21 = (r11 * r24)
			r24 = (0.0 - r6)
			r6 = fma(r11, r20, r24)
			r11 = fma(r20, r2, r1)
			K[15] = fma(r22, r13, r26)
			K[16] = fma(r5, r29, r33)
			r33 = fma(r7, r2, r21)
			K[18] = fma(r6, r13, r3)
			K[17] = fma(r5, r19, r11)
			K[19] = fma(r22, r29, r30)
			r30 = fma(r31, r2, r37)
			K[21] = fma(r6, r29, r35)
			K[7] = fma(r22, r19, r33)
			r33 = fma(r12, r10, r18)
			K[8] = fma(r6, r19, r30)
			K[14] = (r4 + r9)
			K[11] = (r33 + r27)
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
			r8 = fma(0.5, 0.10000000149011612, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[20] * r8)
			r8 = (K[10] * r7)
			r7 = (K[9] * r6)
			r6 = (r5 * K[12])
			r9 = (r5 * K[15])
			r10 = fma(K[16], r7, r6)
			r6 = (r5 * K[18])
			r5 = fma(K[19], r7, r9)
			r9 = fma(K[17], r8, r10)
			r10 = fma(K[21], r7, r6)
			r6 = fma(K[7], r8, r5)
			r5 = (K[13] + r9)
			r9 = fma(K[8], r8, r10)
			r8 = (K[14] + r6)
			r6 = (0.0 + r5)
			r5 = (K[11] + r9)
			r9 = (0.0 + r8)
			r8 = (r6 * W[0][1])
			r10 = (r6 * W[1][1])
			r7 = (0.0 + r5)
			r5 = (r6 * W[2][1])
			r11 = fma(r9, W[0][2], r8)
			r8 = (r6 * W[9][1])
			r12 = fma(r9, W[1][2], r10)
			r10 = (r6 * W[3][1])
			r13 = fma(r9, W[2][2], r5)
			r5 = fma(r7, W[0][3], r11)
			r11 = fma(r9, W[9][2], r8)
			r8 = fma(r7, W[1][3], r12)
			r12 = fma(r9, W[3][2], r10)
			r10 = fma(r7, W[2][3], r13)
			r13 = (r5 + W[0][4])
			r5 = fma(r7, W[9][3], r11)
			r11 = (r8 + W[1][4])
			r8 = fma(r7, W[3][3], r12)
			r12 = (r10 + W[2][4])
			r10 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = (r12 + (-0.10000000149011612))
			r12 = fma(r11, W[7][2], r10)
			r10 = fma(r11, W[6][2], r14)
			r11 = (r6 * W[11][1])
			r14 = (r6 * W[8][1])
			r6 = (r5 + W[9][4])
			r5 = fma(r8, W[7][3], r12)
			r12 = fma(r8, W[6][3], r10)
			r8 = fma(r9, W[11][2], r11)
			r11 = fma(r9, W[8][2], r14)
			r9 = fma(r13, W[7][4], r5)
			r5 = fma(r13, W[6][4], r12)
			r13 = (1.0 / r9)
			r9 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[8][3], r11)
			r11 = (r9 + W[11][4])
			r9 = (r8 + W[8][4])
			r8 = (r5 * r13)
			r5 = (r8 * r11)
			r2 = r9
			r4 = r6
			r1 = r5
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

