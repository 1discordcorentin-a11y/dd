-- oink.industries
-- lua source: lua/zarev/vp/za0420/ew0420_impact__grain_ice.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50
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
			r13 = A.ScaleAttr[1]
			r14 = (r2 * r2)
			r15 = (r4 * r4)
			r16 = (r5 * r5)
			r17 = fma(r7, r7, r14)
			r14 = fma(r6, r6, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r10, r10, r17)
			r17 = fma(r9, r9, r14)
			r14 = sqrt(r16)
			r18 = fma(r11, r11, r15)
			r15 = sqrt(r17)
			r19 = mn(0.0, r12)
			r20 = sqrt(r18)
			r21 = (r19 + (-0.0))
			r19 = clamp(r21, 0.0, 1.0)
			r21 = (r14 > 0.0)
			r22 = (r15 > 0.0)
			r23 = (r19 + r13)
			r19 = (r20 > 0.0)
			r13 = r17
			r24 = r14
			r14 = r18
			r25 = r20
			r20 = r15
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if (not r21) then
				r15 = 0
			end
			r16 = r15
			if r22 then
				r26 = rsq(r17)
				r13 = r26
			end
			if r19 then
				r26 = rsq(r18)
				r24 = r26
			end
			if (not r19) then
				r14 = 0
			end
			r26 = r14
			if (not r19) then
				r25 = 0
			end
			r14 = r25
			if (not r19) then
				r20 = 0
			end
			r25 = r20
			if r21 then
				r20 = (r15 * r2)
				r18 = r20
			else
				r18 = 0
			end
			r20 = r18
			if r21 then
				r17 = (r15 * r7)
				r27 = r17
			else
				r27 = 0
			end
			r17 = r27
			if r22 then
				r28 = (r13 * r4)
				r29 = r28
			else
				r29 = 0
			end
			if r22 then
				r28 = (r13 * r6)
				r30 = r28
			else
				r30 = 0
			end
			if r22 then
				r22 = (r13 * r9)
				r13 = r22
			else
				r13 = 0
			end
			if r21 then
				r21 = (r15 * r10)
				r16 = r21
			end
			if r19 then
				r21 = (r24 * r5)
				r25 = r21
			end
			if r19 then
				r21 = (r24 * r8)
				r14 = r21
			end
			if r19 then
				r19 = (r24 * r11)
				r26 = r19
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[3]
			r24 = A.RandomAttr[2]
			r21 = (r12 + r24)
			r15 = (r24 + r19)
			r22 = (r12 + r19)
			r28 = fma(r21, 0.5, (-0.5))
			r21 = fma(r15, 0.5, (-0.5))
			r15 = fma(r22, 0.5, (-0.5))
			r22 = (r12 * 2.0)
			r31 = floor(r22)
			r22 = (r24 * 2.0)
			r32 = floor(r22)
			r22 = (r3 + (-0.31000000238418579))
			r33 = (r19 * 2.0)
			r34 = floor(r33)
			r33 = (r31 < 0.0)
			r35 = (r33 and 1.0 or 0.0)
			r33 = fma(r22, (-1.4411159233463533), 0.9943699836730957)
			r36 = (r31 > 0.0)
			r31 = (r36 and 1.0 or 0.0)
			r36 = (r21 * 0)
			r21 = (r3 + 0)
			r37 = (r32 < 0.0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r15 * 0)
			r15 = (r32 > 0.0)
			r32 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.12999999523162842))
			r39 = fma(r21, 7.6490001549720814, 0)
			r40 = fma(r21, 7.6490001549720814, 0)
			r41 = fma(r21, 7.6490001549720814, 0)
			r21 = fma(r22, (-1.4411159233463533), 0.9943699836730957)
			r42 = (0.0 - r38)
			r38 = (r42 + r32)
			r42 = fma(r22, (-1.4411159233463533), 0.9943699836730957)
			r22 = (r28 * 0)
			r28 = fma(0, r15, 0.9943699836730957)
			r32 = (0.0 - r35)
			r35 = (r32 + r31)
			r32 = (r34 < 0.0)
			r31 = (r32 and 1.0 or 0.0)
			r32 = fma(0, r15, 0.9943699836730957)
			r43 = (r34 > 0.0)
			r34 = (r43 and 1.0 or 0.0)
			r43 = fma(0, r15, 0.9943699836730957)
			r15 = fma(r22, 2.0, 0.17453292012214661)
			r22 = fma(r36, 2.0, 0.17453292012214661)
			r36 = fma(r37, 2.0, 0.17453292012214661)
			r37 = (0.0 - r31)
			r31 = (r37 + r34)
			r34 = (r3 >= 0)
			r37 = (r34 and 1.0 or 0.0)
			r34 = (r3 >= 0.12999999523162842)
			r44 = (r34 and 1.0 or 0.0)
			r34 = fma(r37, 0, 0)
			r45 = (r3 >= 0.31000000238418579)
			r46 = (r45 and 1.0 or 0.0)
			r45 = (r1 + D[2][4])
			r47 = fma(r37, 0, 0)
			r48 = fma(r37, 0, 0)
			r49 = (0.0 - r44)
			r50 = fma(r37, r49, r37)
			r37 = (0.0 - r46)
			r49 = fma(r44, r37, r44)
			r44 = (r3 >= 1)
			r3 = (r44 and 1.0 or 0.0)
			r44 = fma(r39, r50, r34)
			r39 = fma(r40, r50, r47)
			r40 = (r38 * 1)
			r38 = (r35 * 1)
			r35 = A.InitRotateAttr[1]
			r47 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r37 = fma(r41, r50, r48)
			r41 = (r31 * 1)
			r31 = fma(r43, r49, r44)
			r44 = fma(r32, r49, r39)
			r39 = (0.0 - r3)
			r32 = fma(r46, r39, r46)
			r39 = fma(r28, r49, r37)
			r28 = (r15 * r40)
			r37 = (r22 * r41)
			r49 = fma(r21, r32, r31)
			r21 = fma(r33, r32, r44)
			r44 = fma(r42, r32, r39)
			r42 = fma(r28, (-2.0), r15)
			r15 = fma(r37, (-2.0), r22)
			r22 = (r36 * r38)
			r37 = (r40 * r35)
			r40 = fma(r22, (-2.0), r36)
			r22 = fma(r37, (-2.0), r35)
			r37 = (r41 * r47)
			r41 = (r38 * r34)
			r38 = fma(r37, (-2.0), r47)
			r47 = fma(r41, (-2.0), r34)
			r34 = (r45 * (-0.10469736757103847))
			r41 = exp2(r34)
			r34 = fma((-13.779668519565341), r41, 13.779668519565341)
			r41 = (0.0 - r34)
			r34 = (r45 + r41)
			r41 = (r34 * 14.285715745420021)
			r34 = (r41 * 0.0023999998811632395)
			r41 = (r34 * 0)
			r37 = (r34 * (-1))
			r35 = (r34 * 0)
			r34 = (r37 * r30)
			r36 = (r37 * r27)
			r28 = (r37 * r14)
			r37 = fma(r3, 0, r49)
			r49 = fma(r3, 0, r21)
			r21 = fma(r3, 0, r44)
			r44 = fma(r41, r29, r34)
			r34 = fma(r18, r41, r36)
			r36 = fma(r41, r25, r28)
			r28 = (r12 + (-0.5))
			r12 = (r45 * (-0.10469736757103847))
			r45 = exp2(r12)
			r12 = fma(r45, (-14.285715745420021), 14.285715745420021)
			r45 = (r24 + (-0.5))
			r24 = A.ScaleAttr[3]
			r41 = (r19 + (-0.5))
			r19 = A.ScaleAttr[2]
			r3 = fma(r28, 6.2831854820251465, r22)
			r28 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r39 = A.LocalVecAttr[3]
			r32 = fma(r45, 6.2831854820251465, r38)
			r45 = fma(r41, 6.2831854820251465, r47)
			r47 = fma(r42, r1, r3)
			r42 = A.ScaleAttr[4]
			r3 = fma(r15, r1, r32)
			r32 = fma(r40, r1, r45)
			r40 = A.LocalPosAttr[1]
			r45 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r41 = fma(r35, r16, r34)
			r34 = (r23 * r37)
			r37 = (r21 * r24)
			r24 = fma(r35, r13, r44)
			r44 = fma(r35, r26, r36)
			r36 = (r49 * r19)
			r19 = fma(r12, r22, r41)
			K[18] = (r34 * D[3][2])
			K[12] = (r37 * D[3][4])
			r37 = fma(r12, r28, r24)
			r24 = fma(r12, r39, r44)
			K[14] = (r36 * D[3][3])
			r36 = fma(r37, r42, r40)
			r40 = fma(r19, r42, r45)
			r45 = fma(r24, r42, r15)
			r15 = (r1 * (-0.10469736757103847))
			r42 = exp2(r15)
			r15 = fma((-13.779668519565341), r42, 13.779668519565341)
			r42 = (0.0 - r15)
			r15 = (r1 + r42)
			r42 = (r15 * 14.285715745420021)
			r15 = (r42 * 0.0023999998811632395)
			r42 = (r15 * 0)
			r12 = (r15 * (-1))
			r44 = (r15 * 0)
			r15 = (r12 * r30)
			r30 = (r12 * r27)
			r34 = (r12 * r14)
			r12 = sin(r47)
			r41 = fma(r42, r29, r15)
			r29 = cos(r47)
			r47 = fma(r18, r42, r30)
			r30 = fma(r42, r25, r34)
			r34 = cos(r32)
			r42 = cos(r3)
			r15 = sin(r3)
			r3 = (r1 * (-0.10469736757103847))
			r49 = exp2(r3)
			r3 = fma(r49, (-14.285715745420021), 14.285715745420021)
			r49 = fma(r44, r13, r41)
			r41 = A.EmtMat0Attr[4]
			r13 = sin(r32)
			r32 = (r29 * r15)
			r35 = (r1 < 0.0010000000474974513)
			r1 = (r12 * r15)
			r21 = (r15 * r34)
			r15 = (r36 * r9)
			r23 = (r36 * r6)
			r38 = (r42 * r12)
			r33 = (r42 * r29)
			r31 = (r36 * r4)
			r36 = (r12 * r34)
			r12 = (r42 * r34)
			r42 = (r29 * r34)
			r29 = fma(r44, r16, r47)
			r47 = fma(r44, r26, r30)
			r44 = fma(r40, r7, r23)
			r23 = fma(r40, r2, r31)
			r31 = fma(r40, r10, r15)
			r40 = fma(r13, r33, r1)
			r15 = fma(r13, r1, r33)
			r1 = (0.0 - r32)
			r33 = fma(r13, r38, r1)
			r1 = (0.0 - r38)
			r38 = fma(r13, r32, r1)
			r1 = fma(r3, r22, r29)
			r29 = fma(r3, r39, r47)
			r47 = fma(r3, r28, r49)
			r49 = r47
			r47 = r1
			r1 = r29
			if r35 then
				r35 = (r28 * r28)
				r29 = fma(r22, r22, r35)
				r35 = fma(r39, r39, r29)
				r29 = rsq(r35)
				r35 = (r29 * r28)
				r28 = (r29 * r22)
				r22 = (r29 * r39)
				r29 = fma(r35, (-0.0010000000474974513), r37)
				r35 = fma(r28, (-0.0010000000474974513), r19)
				r28 = fma(r22, (-0.0010000000474974513), r24)
				r49 = r29
				r47 = r35
				r1 = r28
			end
			r28 = (0.0 - r49)
			r49 = (r37 + r28)
			r28 = A.EmtMat1Attr[4]
			r35 = fma(r45, r11, r31)
			r31 = fma(r45, r8, r44)
			r44 = fma(r45, r5, r23)
			r45 = (0.0 - r47)
			r47 = (r19 + r45)
			r45 = (r49 * r4)
			r23 = (r49 * r9)
			r29 = (0.0 - r1)
			r1 = (r24 + r29)
			r29 = A.EmtMat2Attr[4]
			r22 = (r49 * r6)
			r49 = fma(r47, r2, r45)
			r45 = fma(r47, r10, r23)
			r23 = fma(r47, r7, r22)
			K[21] = (r44 + r41)
			r41 = fma(r1, r5, r49)
			r49 = fma(r1, r11, r45)
			r45 = fma(r1, r8, r23)
			r1 = (0.0 + r41)
			r41 = (0.0 + r45)
			r45 = (r1 * r1)
			r23 = (0.0 + r49)
			K[20] = (r31 + r28)
			r31 = fma(r41, r41, r45)
			r45 = fma(r23, r23, r31)
			r31 = sqrt(r45)
			K[10] = (r35 + r29)
			r29 = (r31 < 0.0010000000474974513)
			r31 = r23
			r23 = r41
			r41 = r1
			if r29 then
				r29 = (r37 * r9)
				r9 = (r37 * r6)
				r6 = (r37 * r4)
				r4 = fma(r19, r10, r29)
				r10 = fma(r19, r7, r9)
				r7 = fma(r19, r2, r6)
				r19 = fma(r24, r11, r4)
				r11 = fma(r24, r8, r10)
				r10 = fma(r24, r5, r7)
				r24 = (0.0 + r19)
				r19 = (0.0 + r11)
				r11 = (0.0 + r10)
				r31 = r24
				r23 = r19
				r41 = r11
			end
			r11 = (r31 * r27)
			r19 = (r23 * r16)
			r24 = (r11 == r19)
			if r24 then
				r19 = fma(r14, 0.0010000000474974513, r27)
				r17 = r19
			end
			if r24 then
				r19 = fma(r25, 0.0010000000474974513, r18)
				r20 = r19
			end
			r19 = (r41 * r41)
			r18 = r16
			if r24 then
				r24 = fma(r26, 0.0010000000474974513, r16)
				r18 = r24
			end
			r24 = fma(r23, r23, r19)
			r19 = fma(r31, r31, r24)
			r24 = rsq(r19)
			r19 = (r24 * r31)
			r31 = (r24 * r41)
			r41 = (r24 * r23)
			r23 = (0.0 - r20)
			r24 = (r19 * r23)
			r23 = (0.0 - r18)
			r26 = (r41 * r23)
			r23 = (0.0 - r17)
			r16 = (0.0 - r26)
			r26 = fma(r19, r23, r16)
			r16 = (0.0 - r18)
			r18 = (0.0 - r24)
			r24 = fma(r31, r16, r18)
			r18 = (0.0 - r17)
			r17 = (r31 * r18)
			r18 = (r26 * r26)
			r16 = (0.0 - r20)
			r20 = (0.0 - r17)
			r17 = fma(r41, r16, r20)
			r20 = fma(r24, r24, r18)
			r18 = fma(r17, r17, r20)
			r20 = rsq(r18)
			r18 = (r42 * r41)
			r16 = (r26 * r20)
			r26 = (r24 * r20)
			r24 = (r42 * r31)
			r23 = (r40 * r31)
			r25 = (r17 * r20)
			r20 = (r42 * r19)
			r42 = (r40 * r41)
			r17 = (0.0 - r16)
			r27 = fma(r13, r17, r24)
			r24 = (r40 * r19)
			r40 = fma(r12, r16, r23)
			r23 = (r41 * r25)
			r17 = (0.0 - r26)
			r14 = fma(r13, r17, r18)
			r17 = (0.0 - r25)
			r18 = fma(r13, r17, r20)
			r13 = (r38 * r41)
			r20 = fma(r12, r26, r42)
			r42 = fma(r12, r25, r24)
			r12 = (r38 * r31)
			r24 = (r19 * r16)
			r17 = (0.0 - r23)
			r23 = fma(r19, r26, r17)
			r17 = (r31 * r26)
			r11 = fma(r21, r26, r13)
			r13 = (r38 * r19)
			r38 = fma(r21, r16, r12)
			r12 = (0.0 - r24)
			r24 = fma(r31, r25, r12)
			K[19] = fma(r36, r23, r27)
			r27 = (0.0 - r17)
			r17 = fma(r41, r16, r27)
			K[11] = fma(r33, r23, r40)
			K[9] = fma(r15, r23, r38)
			K[8] = fma(r36, r24, r14)
			K[7] = fma(r36, r17, r18)
			K[13] = fma(r33, r24, r20)
			r20 = fma(r21, r25, r13)
			K[15] = fma(r33, r17, r42)
			K[16] = fma(r15, r24, r11)
			K[17] = fma(r15, r17, r20)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r8)
			r8 = (K[12] * r7)
			r7 = (K[14] * r5)
			r5 = (r7 * K[19])
			r9 = (r7 * K[8])
			r10 = fma(r6, K[11], r5)
			r5 = (r7 * K[7])
			r7 = fma(r6, K[13], r9)
			r9 = fma(r8, K[9], r10)
			r10 = fma(r6, K[15], r5)
			r6 = fma(r8, K[16], r7)
			r7 = (K[21] + r9)
			r9 = fma(r8, K[17], r10)
			r10 = (K[20] + r6)
			r6 = (0.0 + r7)
			r7 = (K[10] + r9)
			r9 = (0.0 + r10)
			r10 = (r6 * W[0][1])
			r8 = (r6 * W[1][1])
			r5 = (0.0 + r7)
			r7 = (r6 * W[2][1])
			r11 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r8)
			r8 = (r6 * W[3][1])
			r12 = fma(r9, W[2][2], r7)
			r7 = fma(r5, W[0][3], r11)
			r11 = (r6 * W[11][1])
			r13 = (r6 * W[8][1])
			r14 = fma(r5, W[1][3], r10)
			r10 = (r6 * W[9][1])
			r6 = fma(r5, W[2][3], r12)
			r12 = (r7 + W[0][4])
			r7 = fma(r9, W[3][2], r8)
			r8 = (r14 + W[1][4])
			r14 = (r6 + W[2][4])
			r6 = (r12 * W[7][1])
			r15 = (r12 * W[6][1])
			r12 = (r14 + 0)
			r14 = fma(r8, W[7][2], r6)
			r6 = fma(r5, W[3][3], r7)
			r7 = fma(r9, W[11][2], r11)
			r11 = fma(r9, W[8][2], r13)
			r13 = fma(r8, W[6][2], r15)
			r15 = fma(r9, W[9][2], r10)
			r10 = fma(r12, W[7][3], r14)
			r14 = (r6 + W[3][4])
			r6 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[8][3], r11)
			r11 = fma(r12, W[6][3], r13)
			r13 = fma(r14, W[7][4], r10)
			r10 = fma(r5, W[9][3], r15)
			r15 = (1.0 / r13)
			r13 = fma(r14, W[6][4], r11)
			r11 = (r13 * r15)
			r15 = (r6 + W[11][4])
			r6 = (r7 + W[8][4])
			r7 = (r10 + W[9][4])
			r10 = (r11 * r15)
			r3 = r6
			r4 = r7
			r1 = r10
			r2 = r15
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

