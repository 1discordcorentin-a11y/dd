-- oink.industries
-- lua source: lua/zarev/vp/za0172/ew0172_bullet__rock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			K[44] = A.EmtMat0Attr[1]
			K[11] = A.EmtMat0Attr[2]
			K[37] = A.EmtMat0Attr[3]
			K[41] = A.EmtMat1Attr[1]
			K[43] = A.EmtMat1Attr[2]
			K[34] = A.EmtMat1Attr[3]
			K[16] = A.EmtMat2Attr[1]
			K[39] = A.EmtMat2Attr[2]
			K[33] = A.EmtMat2Attr[3]
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = (K[44] * K[44])
			r5 = (K[11] * K[11])
			r6 = (K[37] * K[37])
			r7 = fma(K[41], K[41], r4)
			r4 = fma(K[43], K[43], r5)
			r5 = fma(K[34], K[34], r6)
			r6 = fma(K[16], K[16], r7)
			r7 = fma(K[39], K[39], r4)
			r4 = sqrt(r6)
			r8 = fma(K[33], K[33], r5)
			r5 = sqrt(r7)
			r9 = mn(0.0, r2)
			r10 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r12 = (r9 + r1)
			r9 = (r10 > 0.0)
			r13 = r6
			r14 = r10
			r10 = r5
			r5 = r1
			if r11 then
				r1 = rsq(r6)
				r13 = r1
			end
			r1 = r13
			if r4 then
				r6 = rsq(r7)
				r7 = r6
			else
				r7 = 0
			end
			r6 = r7
			if r9 then
				r7 = rsq(r8)
				r14 = r7
			end
			if (not r4) then
				r6 = 0
			end
			K[15] = r6
			if (not r9) then
				r10 = 0
			end
			K[10] = r10
			if (not r9) then
				r5 = 0
			end
			K[35] = r5
			if r11 then
				r5 = (r13 * K[44])
				K[23] = r5
			else
				K[23] = 0
			end
			if r11 then
				r5 = (r13 * K[41])
				K[42] = r5
			else
				K[42] = 0
			end
			if r11 then
				r11 = (r13 * K[16])
				K[17] = r11
			else
				K[17] = 0
			end
			if r4 then
				r11 = (r6 * K[11])
				K[51] = r11
			else
				K[51] = 0
			end
			if r4 then
				r11 = (r6 * K[43])
				K[49] = r11
			else
				K[49] = 0
			end
			if r4 then
				r4 = (r6 * K[39])
				K[15] = r4
			end
			if r9 then
				r4 = (r14 * K[37])
				K[35] = r4
			end
			if r9 then
				r4 = (r14 * K[34])
				K[10] = r4
			end
			if r9 then
				r4 = (r14 * K[33])
				r1 = r4
			end
			K[21] = r1
			if (not r9) then
				K[21] = 0
			end
			r9 = (1.0 / r3)
			r3 = (K[5] * r9)
			r9 = A.RandomAttr[2]
			r1 = A.RandomAttr[3]
			r4 = (r2 * 2.0)
			r14 = floor(r4)
			r4 = (r2 + r9)
			r6 = (r9 + r1)
			r11 = (r2 + r1)
			r13 = (r14 < 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = fma(r4, 0.5, (-0.5))
			r4 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r9 * 2.0)
			r10 = floor(r11)
			r11 = (0.0 - r5)
			r5 = (r11 + r14)
			r14 = (K[5] + D[2][4])
			K[36] = A.LocalVecAttr[1]
			K[38] = A.LocalVecAttr[2]
			K[32] = A.LocalVecAttr[3]
			r11 = (r1 * 2.0)
			r7 = (r3 + 0)
			r8 = floor(r11)
			r11 = (r3 + (-0.12999999523162842))
			r15 = (r10 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r7, 7.6490001549720814, 0)
			r17 = fma(r7, 7.6490001549720814, 0)
			r18 = fma(r7, 7.6490001549720814, 0)
			r7 = fma(0, r11, 0.9943699836730957)
			r19 = fma(0, r11, 0.9943699836730957)
			r20 = fma(0, r11, 0.9943699836730957)
			r11 = (r3 + (-0.31000000238418579))
			r21 = (r10 > 0.0)
			r10 = (r21 and 1.0 or 0.0)
			r21 = (r8 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r8 > 0.0)
			r8 = (r21 and 1.0 or 0.0)
			r21 = fma(r11, (-1.4411159233463533), 0.9943699836730957)
			r23 = fma(r11, (-1.4411159233463533), 0.9943699836730957)
			r24 = fma(r11, (-1.4411159233463533), 0.9943699836730957)
			r11 = (r14 * (-0.029146317580716615))
			r25 = exp2(r11)
			r11 = fma((-49.498363421199251), r25, 49.498363421199251)
			r25 = (0.0 - r11)
			r11 = (r14 + r25)
			r25 = (r11 * 50.000047683761295)
			r11 = (r25 * 0.0010000000474974513)
			r25 = (r11 * 0)
			r26 = (r11 * (-1))
			r27 = (r11 * 0)
			r11 = (r26 * K[49])
			r28 = (r26 * K[10])
			r29 = (r26 * K[42])
			r26 = (0.0 - r16)
			r16 = (r26 + r10)
			r10 = (0.0 - r22)
			r22 = (r10 + r8)
			r8 = fma(r25, K[51], r11)
			r11 = fma(r25, K[35], r28)
			r28 = fma(r25, K[23], r29)
			r29 = (r14 * (-0.029146317580716615))
			r14 = exp2(r29)
			r29 = fma(r14, (-50.000047683761295), 50.000047683761295)
			r14 = fma(r27, K[15], r8)
			r8 = (K[5] * (-0.029146317580716615))
			r25 = exp2(r8)
			r8 = fma((-49.498363421199251), r25, 49.498363421199251)
			r25 = (0.0 - r8)
			r8 = (K[5] + r25)
			r25 = (r8 * 50.000047683761295)
			r8 = (r25 * 0.0010000000474974513)
			r25 = (r8 * 0)
			r10 = (r8 * (-1))
			r26 = (r8 * 0)
			r8 = (r10 * K[42])
			r30 = (r10 * K[49])
			r31 = (r10 * K[10])
			r10 = fma(r27, K[17], r28)
			r28 = fma(r27, K[21], r11)
			r11 = (K[5] < 0.0010000000474974513)
			r27 = fma(r25, K[23], r8)
			r8 = fma(r25, K[51], r30)
			r30 = fma(r25, K[35], r31)
			r31 = fma(r29, K[36], r10)
			r10 = fma(r29, K[32], r28)
			r28 = fma(r29, K[38], r14)
			r14 = fma(r26, K[17], r27)
			r27 = fma(r26, K[15], r8)
			r8 = fma(r26, K[21], r30)
			r30 = (K[5] * (-0.029146317580716615))
			r26 = exp2(r30)
			r30 = fma(r26, (-50.000047683761295), 50.000047683761295)
			r26 = fma(r30, K[36], r14)
			r14 = fma(r30, K[38], r27)
			r27 = fma(r30, K[32], r8)
			K[18] = r26
			K[20] = r14
			K[19] = r27
			if r11 then
				r11 = (K[36] * K[36])
				r27 = fma(K[38], K[38], r11)
				r11 = fma(K[32], K[32], r27)
				r27 = rsq(r11)
				r11 = (r27 * K[38])
				r14 = (r27 * K[36])
				r26 = (r27 * K[32])
				r27 = fma(r11, (-0.0010000000474974513), r28)
				r11 = fma(r14, (-0.0010000000474974513), r31)
				r14 = fma(r26, (-0.0010000000474974513), r10)
				K[18] = r11
				K[20] = r27
				K[19] = r14
			end
			r14 = (0.0 - K[18])
			r27 = (r31 + r14)
			r14 = (r13 * 0)
			r13 = (r4 * 0)
			r4 = (0.0 - K[20])
			r11 = (r28 + r4)
			r4 = (r6 * 0.087266460061073303)
			r6 = (r27 * K[44])
			r26 = (r27 * K[16])
			r30 = fma(r13, 2.0, 0)
			r13 = (r27 * K[41])
			r27 = (0.0 - K[19])
			r8 = (r10 + r27)
			r27 = fma(r11, K[11], r6)
			r6 = fma(r11, K[39], r26)
			r26 = fma(r11, K[43], r13)
			r13 = (r3 >= 0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = fma(r8, K[37], r27)
			r27 = fma(r8, K[33], r6)
			r6 = fma(r8, K[34], r26)
			r26 = (K[5] * (-0.0072315623172004625))
			r8 = (r3 >= 0.12999999523162842)
			r29 = (r8 and 1.0 or 0.0)
			r8 = (0.0 + r13)
			K[12] = r8
			r13 = (0.0 + r27)
			K[52] = r13
			r27 = (0.0 + r6)
			r6 = fma(r11, 0, 0)
			r25 = (r8 * r8)
			r8 = fma(r11, 0, 0)
			r32 = fma(r11, 0, 0)
			r33 = (0.0 - r29)
			r34 = fma(r11, r33, r11)
			r33 = fma(r14, 2.0, 0)
			r14 = fma(r27, r27, r25)
			r25 = exp2(r26)
			r26 = fma(r4, 2.0, 0.17453292012214661)
			r4 = fma(r15, r34, r6)
			r15 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			K[30] = r27
			r27 = (r3 >= 0.31000000238418579)
			r35 = (r27 and 1.0 or 0.0)
			r27 = fma(r17, r34, r8)
			r17 = fma(r13, r13, r14)
			r14 = fma(r18, r34, r32)
			r34 = sqrt(r17)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r35)
			r18 = fma(r29, r17, r29)
			r17 = (r16 * 0)
			r16 = (r22 * 0)
			r22 = fma(r25, (-200.00019073504518), 200.00019073504518)
			r25 = (r5 * 0)
			r5 = (0.0 - r3)
			r29 = fma(r35, r5, r35)
			r5 = fma(r7, r18, r4)
			r7 = fma(r19, r18, r27)
			r19 = fma(r20, r18, r14)
			r14 = (r33 * r17)
			r18 = (r30 * r16)
			r20 = (r34 < 0.0010000000474974513)
			r34 = (r26 * r25)
			r27 = fma(r21, r29, r5)
			r5 = fma(r23, r29, r7)
			r7 = fma(r24, r29, r19)
			r19 = fma(r14, (-2.0), r33)
			r14 = fma(r18, (-2.0), r30)
			r18 = fma(r34, (-2.0), r26)
			r26 = (r17 * r15)
			r17 = (r16 * r6)
			if r20 then
				r20 = (r31 * K[16])
				r16 = (r31 * K[41])
				r34 = (r31 * K[44])
				r30 = fma(r28, K[39], r20)
				r20 = fma(r28, K[43], r16)
				r16 = fma(r28, K[11], r34)
				r34 = fma(r10, K[33], r30)
				r30 = fma(r10, K[34], r20)
				r20 = fma(r10, K[37], r16)
				r16 = (0.0 + r34)
				r34 = (0.0 + r30)
				r30 = (0.0 + r20)
				K[12] = r30
				K[52] = r16
				K[30] = r34
			end
			r34 = (K[12] * K[12])
			r16 = A.ScaleAttr[3]
			r30 = fma(r26, (-2.0), r15)
			r15 = (K[52] * K[49])
			r26 = (K[30] * K[15])
			r20 = fma(r17, (-2.0), r6)
			r6 = A.ScaleAttr[2]
			r17 = (r25 * r11)
			r25 = fma(K[30], K[30], r34)
			r34 = (r1 + (-0.5))
			r1 = (r15 == r26)
			r15 = (r9 + (-0.5))
			r9 = fma(r17, (-2.0), r11)
			r11 = fma(K[52], K[52], r25)
			r25 = rsq(r11)
			r11 = (r2 + (-0.5))
			r2 = fma(r3, 0, r5)
			r5 = fma(r34, 6.2831854820251465, r9)
			r34 = fma(r15, 6.2831854820251465, r20)
			r20 = fma(r3, 0, r27)
			r27 = fma(r11, 6.2831854820251465, r30)
			r30 = K[49]
			r11 = K[15]
			r15 = K[51]
			if r1 then
				r9 = fma(K[10], 0.0010000000474974513, K[49])
				r30 = r9
			end
			if r1 then
				r9 = fma(K[21], 0.0010000000474974513, K[15])
				r11 = r9
			end
			r9 = fma(r18, r22, r5)
			if r1 then
				r1 = fma(K[35], 0.0010000000474974513, K[51])
				r15 = r1
			end
			r1 = fma(r14, r22, r34)
			r34 = (r25 * K[12])
			r14 = (r25 * K[30])
			r5 = (r25 * K[52])
			r25 = fma(r19, r22, r27)
			r27 = (r2 * r6)
			r6 = fma(r3, 0, r7)
			r3 = (0.0 - r30)
			r7 = (r34 * r3)
			r3 = (0.0 - r11)
			r2 = (r14 * r3)
			r3 = (0.0 - r15)
			r19 = (r5 * r3)
			r3 = (r12 * r20)
			K[40] = (r27 * D[3][3])
			r27 = (r6 * r16)
			r6 = (0.0 - r15)
			r15 = (0.0 - r7)
			r7 = fma(r14, r6, r15)
			r15 = (0.0 - r30)
			r30 = (0.0 - r2)
			r2 = fma(r5, r15, r30)
			r15 = (0.0 - r11)
			r11 = (0.0 - r19)
			r19 = fma(r34, r15, r11)
			K[46] = (r3 * D[3][2])
			r3 = sin(r25)
			r11 = cos(r25)
			r25 = (r2 * r2)
			r15 = cos(r9)
			r30 = sin(r9)
			r9 = cos(r1)
			r6 = sin(r1)
			r1 = fma(r19, r19, r25)
			K[45] = (r27 * D[3][4])
			r27 = fma(r7, r7, r1)
			r1 = rsq(r27)
			r27 = (r3 * r30)
			r25 = (r11 * r15)
			r16 = (r30 * r11)
			r12 = (r3 * r15)
			r20 = (r30 * r9)
			r30 = (r15 * r9)
			r15 = (r3 * r9)
			r3 = (r11 * r9)
			r9 = fma(r6, r27, r25)
			r11 = fma(r6, r25, r27)
			r27 = (0.0 - r16)
			r25 = fma(r6, r12, r27)
			r27 = (0.0 - r12)
			r12 = fma(r6, r16, r27)
			r16 = (r7 * r1)
			r7 = (r2 * r1)
			r2 = (r19 * r1)
			r19 = (r20 * r34)
			r1 = (r20 * r14)
			r27 = (r20 * r5)
			r20 = (r9 * r34)
			r22 = (r14 * r16)
			r18 = (r9 * r14)
			r17 = (r9 * r5)
			r9 = (r5 * r7)
			r26 = fma(r30, r7, r19)
			r19 = fma(r25, r7, r20)
			r20 = (0.0 - r22)
			r22 = fma(r5, r2, r20)
			r20 = fma(r30, r2, r1)
			r1 = fma(r25, r2, r18)
			r18 = A.ScaleAttr[4]
			r33 = fma(r25, r16, r17)
			r25 = fma(r30, r16, r27)
			r30 = (r12 * r5)
			r5 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r29 = (r12 * r14)
			r24 = (r12 * r34)
			r12 = (r34 * r2)
			r23 = (0.0 - r9)
			r9 = fma(r34, r16, r23)
			K[53] = fma(r15, r22, r19)
			r19 = fma(r11, r16, r30)
			r16 = fma(r11, r2, r29)
			r2 = fma(r11, r7, r24)
			r11 = (0.0 - r12)
			r12 = fma(r14, r7, r11)
			r7 = (0.0 - r22)
			K[29] = fma(r6, r7, r26)
			K[28] = fma(r15, r9, r1)
			r1 = (0.0 - r9)
			K[27] = fma(r6, r1, r20)
			K[26] = fma(r3, r22, r2)
			K[31] = fma(r15, r12, r33)
			r15 = (0.0 - r12)
			K[25] = fma(r6, r15, r25)
			K[24] = fma(r3, r9, r16)
			K[22] = fma(r3, r12, r19)
			r3 = fma(r31, r18, r5)
			r5 = A.EmtMat2Attr[4]
			r31 = fma(r10, r18, r17)
			r17 = A.EmtMat1Attr[4]
			r10 = fma(r28, r18, r27)
			r27 = A.EmtMat0Attr[4]
			r28 = (r3 * K[44])
			r18 = (r3 * K[16])
			r19 = (r3 * K[41])
			r3 = fma(r10, K[39], r18)
			r18 = fma(r10, K[43], r19)
			r19 = fma(r10, K[11], r28)
			r10 = fma(r31, K[33], r3)
			r3 = fma(r31, K[34], r18)
			r18 = fma(r31, K[37], r19)
			K[13] = (r10 + r5)
			K[14] = (r3 + r17)
			K[48] = (r18 + r27)
			r27 = (0.0 - W[17][1])
			r18 = (K[48] + r27)
			r27 = (0.0 - W[17][2])
			r3 = (K[14] + r27)
			K[8] = (0.0 - K[48])
			K[9] = (0.0 - K[14])
			K[47] = (0.0 - K[13])
			r27 = (r18 * r18)
			r18 = (0.0 - W[17][3])
			r17 = (K[13] + r18)
			r18 = fma(r3, r3, r27)
			r3 = fma(r17, r17, r18)
			r17 = sqrt(r3)
			r3 = mn(r17, 0.5)
			K[50] = (r3 * 2)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = K[12]
			r9 = K[30]
			r10 = K[52]
			r11 = (K[40] * r5)
			r5 = (K[46] * r8)
			r8 = (K[45] * r7)
			r7 = (r11 * K[53])
			r12 = nx
			r13 = ny
			r14 = nz
			r15 = (r11 * K[28])
			r16 = fma(r5, K[29], r7)
			r7 = (r11 * K[31])
			r11 = fma(r5, K[27], r15)
			r15 = fma(r8, K[26], r16)
			r16 = fma(r5, K[25], r7)
			r7 = fma(r8, K[24], r11)
			r11 = (0.0 + r15)
			r15 = fma(r8, K[22], r16)
			r8 = (0.0 + r7)
			r7 = (r11 * r11)
			r16 = (K[28] * r13)
			r13 = (0.0 + r15)
			r15 = fma(r8, r8, r7)
			r7 = fma(K[27], r12, r16)
			r16 = fma(r13, r13, r15)
			r15 = sqrt(r16)
			r12 = fma(K[24], r14, r7)
			r7 = (r15 > 0.0)
			r14 = (K[14] + r8)
			r5 = (K[48] + r11)
			r17 = (K[13] + r13)
			r18 = r12
			r12 = K[22]
			r19 = r15
			r15 = K[28]
			r20 = r5
			r21 = r14
			r22 = r17
			if r7 then
				r7 = (0.0 < D[2][4])
				if r7 then
					r18 = D[2][4]
				end
				if r7 then
					r23 = (1.0 / r18)
					r12 = r23
				end
				r23 = r12
				if r7 then
					r18 = (r12 * K[12])
					r19 = r18
				end
				r18 = r19
				if r7 then
					r19 = (r12 * K[30])
					r15 = r19
				end
				r19 = r15
				if r7 then
					r15 = (r12 * K[52])
					r23 = r15
				end
				r15 = r23
				if (not r7) then
					r7 = (K[5] + 1.0)
					r23 = ((-0.029146317580716615) * r7)
					r12 = exp2(r23)
					r23 = fma((-49.498363421199251), r12, 49.498363421199251)
					r12 = (0.0 - r23)
					r23 = (r7 + r12)
					r12 = (r23 * 50.000047683761295)
					r23 = (r12 * 0.0010000000474974513)
					r12 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[42])
					r26 = (r24 * K[49])
					r27 = (r24 * K[10])
					r24 = fma(r12, K[23], r23)
					r23 = fma(r12, K[51], r26)
					r26 = fma(r12, K[35], r27)
					r12 = fma(r25, K[17], r24)
					r24 = ((-0.029146317580716615) * r7)
					r7 = exp2(r24)
					r24 = fma(r7, (-50.000047683761295), 50.000047683761295)
					r7 = fma(r25, K[15], r23)
					r23 = fma(r24, K[36], r12)
					r12 = fma(r25, K[21], r26)
					r26 = fma(r24, K[38], r7)
					r7 = (0.0 - K[18])
					r25 = (r23 + r7)
					r7 = fma(r24, K[32], r12)
					r12 = (0.0 - K[20])
					r24 = (r26 + r12)
					r26 = (r25 * K[44])
					r12 = (r25 * K[41])
					r23 = (r25 * K[16])
					r25 = (0.0 - K[19])
					r27 = (r7 + r25)
					r25 = fma(r24, K[11], r26)
					r26 = fma(r24, K[43], r12)
					r12 = fma(r24, K[39], r23)
					r23 = fma(r27, K[37], r25)
					r25 = fma(r27, K[34], r26)
					r26 = fma(r27, K[33], r12)
					r12 = (0.0 + r23)
					r23 = (0.0 + r25)
					r25 = (0.0 + r26)
					r6 = r12
					r9 = r23
					r10 = r25
					r18 = r12
					r15 = r25
					r19 = r23
				end
				r23 = (r6 * r6)
				r25 = rsq(r16)
				r16 = fma(r9, r9, r23)
				r23 = fma(r10, r10, r16)
				r16 = (r11 * r25)
				r11 = sqrt(r23)
				r12 = (r8 * r25)
				r8 = (r13 * r25)
				r13 = (r11 > 0.0)
				if r13 then
					r13 = rsq(r23)
					r23 = (r13 * r6)
					r6 = (r13 * r9)
					r9 = (r16 * r23)
					r23 = (r13 * r10)
					r13 = fma(r12, r6, r9)
					r12 = (r18 * 0.30000001192092896)
					r18 = (r15 * 0.30000001192092896)
					r15 = fma(r8, r23, r13)
					r23 = (r19 * 0.30000001192092896)
					r19 = fma(r15, r12, r5)
					r5 = fma(r15, r23, r14)
					r23 = fma(r15, r18, r17)
					r20 = r19
					r21 = r5
					r22 = r23
				end
			end
			r23 = (K[8] + r20)
			r20 = (K[9] + r21)
			r21 = (K[47] + r22)
			r22 = fma(K[50], r23, K[48])
			r23 = fma(K[50], r20, K[14])
			r20 = fma(K[50], r21, K[13])
			r21 = (r22 * W[0][1])
			r5 = (r22 * W[1][1])
			r19 = (r22 * W[2][1])
			r17 = (r22 * W[9][1])
			r18 = fma(r23, W[0][2], r21)
			r21 = fma(r23, W[1][2], r5)
			r5 = fma(r23, W[2][2], r19)
			r19 = (r22 * W[3][1])
			r15 = fma(r23, W[9][2], r17)
			r17 = fma(r20, W[0][3], r18)
			r18 = fma(r20, W[1][3], r21)
			r21 = fma(r20, W[2][3], r5)
			r5 = fma(r23, W[3][2], r19)
			r19 = fma(r20, W[9][3], r15)
			r15 = (r17 + W[0][4])
			r17 = (r18 + W[1][4])
			r18 = (r21 + W[2][4])
			r21 = fma(r20, W[3][3], r5)
			r5 = (r19 + W[9][4])
			r19 = (r15 * W[7][1])
			r14 = (r15 * W[6][1])
			r15 = (r18 + 0)
			r18 = (r21 + W[3][4])
			r21 = fma(r17, W[7][2], r19)
			r19 = fma(r17, W[6][2], r14)
			r14 = (r22 * W[11][1])
			r17 = (r22 * W[8][1])
			r22 = fma(r15, W[7][3], r21)
			r21 = fma(r15, W[6][3], r19)
			r15 = fma(r23, W[11][2], r14)
			r14 = fma(r23, W[8][2], r17)
			r17 = fma(r18, W[7][4], r22)
			r22 = fma(r18, W[6][4], r21)
			r21 = (1.0 / r17)
			r17 = fma(r20, W[11][3], r15)
			r15 = fma(r20, W[8][3], r14)
			r14 = (r17 + W[11][4])
			r17 = (r15 + W[8][4])
			r15 = (r22 * r21)
			r22 = (r15 * r14)
			r2 = r17
			r3 = r5
			r1 = r22
			r4 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

