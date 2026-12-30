-- oink.industries
-- lua source: lua/zarev/vp/za0444/cmn_impact_tp05_00__grain_rock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54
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
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = (r5 * r5)
			r17 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r9, r9, r17)
			r17 = fma(r10, r10, r14)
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
			r20 = r14
			r14 = r15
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
				r13 = rsq(r17)
				r17 = r13
			else
				r17 = 0
			end
			r13 = r17
			if r19 then
				r17 = rsq(r18)
				r20 = r17
			end
			r17 = r20
			if (not r22) then
				r13 = 0
			end
			r20 = r13
			if (not r22) then
				r14 = 0
			end
			r18 = r14
			if (not r19) then
				r17 = 0
			end
			r14 = r17
			if r21 then
				r24 = (r15 * r4)
				r25 = r24
			else
				r25 = 0
			end
			if r21 then
				r24 = (r15 * r6)
				r26 = r24
			else
				r26 = 0
			end
			if r22 then
				r24 = (r13 * r2)
				r18 = r24
			end
			r24 = r18
			if r22 then
				r27 = (r13 * r7)
				r28 = r27
			else
				r28 = 0
			end
			r27 = r28
			if r19 then
				r29 = (r17 * r5)
				r30 = r29
			else
				r30 = 0
			end
			if r19 then
				r29 = (r17 * r8)
				r31 = r29
			else
				r31 = 0
			end
			if r21 then
				r21 = (r15 * r9)
				r16 = r21
			end
			if r22 then
				r22 = (r13 * r10)
				r20 = r22
			end
			r22 = r20
			if r19 then
				r19 = (r17 * r11)
				r14 = r19
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[2]
			r17 = A.RandomAttr[3]
			r13 = (r12 + r19)
			r21 = (r19 + r17)
			r15 = (r12 + r17)
			r29 = fma(r13, 0.5, (-0.5))
			r13 = fma(r21, 0.5, (-0.5))
			r21 = fma(r15, 0.5, (-0.5))
			r15 = (r12 * 2.0)
			r32 = floor(r15)
			r15 = (r32 < 0.0)
			r33 = (r15 and 1.0 or 0.0)
			r15 = (r32 > 0.0)
			r32 = (r15 and 1.0 or 0.0)
			r15 = A.LocalVecAttr[1]
			r34 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r36 = (r1 + D[2][4])
			r37 = (0.0 - r33)
			r33 = (r37 + r32)
			r32 = (r17 * 2.0)
			r37 = (r19 * 2.0)
			r38 = floor(r32)
			r32 = (r3 + (-0.12999999523162842))
			r39 = floor(r37)
			r37 = (r3 + 0)
			r40 = (r3 + (-0.31000000238418579))
			r41 = fma(0, r32, 0.9943699836730957)
			r42 = fma(0, r32, 0.9943699836730957)
			r43 = fma(0, r32, 0.9943699836730957)
			r32 = fma(r37, 7.6490001549720814, 0)
			r44 = (r38 < 0.0)
			r45 = (r44 and 1.0 or 0.0)
			r44 = fma(r37, 7.6490001549720814, 0)
			r46 = (r38 > 0.0)
			r38 = (r46 and 1.0 or 0.0)
			r46 = (r39 < 0.0)
			r47 = (r46 and 1.0 or 0.0)
			r46 = fma(r37, 7.6490001549720814, 0)
			r37 = fma(r40, (-1.4411159233463533), 0.9943699836730957)
			r48 = (r39 > 0.0)
			r39 = (r48 and 1.0 or 0.0)
			r48 = fma(r40, (-1.4411159233463533), 0.9943699836730957)
			r49 = fma(r40, (-1.4411159233463533), 0.9943699836730957)
			r40 = (r36 * (-0.10469736757103847))
			r50 = exp2(r40)
			r40 = fma((-13.779668519565341), r50, 13.779668519565341)
			r50 = (0.0 - r40)
			r40 = (r36 + r50)
			r50 = (r40 * 14.285715745420021)
			r40 = (r50 * 0.0023999998811632395)
			r50 = (r40 * 0)
			r51 = (r40 * (-1))
			r52 = (r40 * 0)
			r40 = (r51 * r28)
			r53 = (r51 * r31)
			r54 = (r51 * r26)
			r51 = (0.0 - r47)
			r47 = (r51 + r39)
			r51 = (0.0 - r45)
			r45 = (r51 + r38)
			r38 = fma(r18, r50, r40)
			r40 = fma(r50, r30, r53)
			r53 = fma(r50, r25, r54)
			r54 = (r36 * (-0.10469736757103847))
			r36 = exp2(r54)
			r54 = fma(r36, (-14.285715745420021), 14.285715745420021)
			r36 = fma(r52, r20, r38)
			r38 = fma(r52, r16, r53)
			r53 = fma(r52, r14, r40)
			r52 = (r1 * (-0.10469736757103847))
			r40 = exp2(r52)
			r52 = fma((-13.779668519565341), r40, 13.779668519565341)
			r40 = (0.0 - r52)
			r52 = (r1 + r40)
			r40 = (r52 * 14.285715745420021)
			r52 = (r40 * 0.0023999998811632395)
			r40 = (r52 * 0)
			r50 = (r52 * (-1))
			r51 = (r52 * 0)
			r52 = (r50 * r26)
			r26 = (r50 * r28)
			r39 = (r50 * r31)
			r50 = fma(r54, r34, r36)
			r36 = fma(r54, r15, r38)
			r38 = fma(r54, r35, r53)
			r53 = fma(r40, r25, r52)
			r52 = fma(r18, r40, r26)
			r26 = fma(r40, r30, r39)
			r40 = (r1 * (-0.10469736757103847))
			r39 = exp2(r40)
			r40 = fma(r39, (-14.285715745420021), 14.285715745420021)
			r39 = (r1 < 0.0010000000474974513)
			r25 = fma(r51, r20, r52)
			r52 = fma(r51, r14, r26)
			r26 = fma(r51, r16, r53)
			r16 = (r3 >= 0)
			r53 = (r16 and 1.0 or 0.0)
			r16 = fma(r40, r34, r25)
			r25 = fma(r40, r35, r52)
			r52 = (r3 >= 0.12999999523162842)
			r51 = (r52 and 1.0 or 0.0)
			r52 = fma(r40, r15, r26)
			r40 = r52
			r52 = r16
			r16 = r25
			if r39 then
				r39 = (r15 * r15)
				r25 = fma(r34, r34, r39)
				r39 = fma(r35, r35, r25)
				r25 = rsq(r39)
				r39 = (r25 * r15)
				r15 = (r25 * r34)
				r34 = (r25 * r35)
				r25 = fma(r39, (-0.0010000000474974513), r36)
				r39 = fma(r15, (-0.0010000000474974513), r50)
				r15 = fma(r34, (-0.0010000000474974513), r38)
				r40 = r25
				r52 = r39
				r16 = r15
			end
			r15 = fma(r53, 0, 0)
			r39 = (r29 * 0)
			r29 = (0.0 - r40)
			r40 = (r36 + r29)
			r29 = fma(r53, 0, 0)
			r25 = (r13 * 0)
			r13 = fma(r53, 0, 0)
			r34 = (r21 * 0)
			r21 = (0.0 - r51)
			r35 = fma(r53, r21, r53)
			r53 = fma(r39, 2.0, 0.17453292012214661)
			r39 = (0.0 - r52)
			r52 = (r50 + r39)
			r39 = (r40 * r4)
			r21 = fma(r25, 2.0, 0.17453292012214661)
			r25 = fma(r34, 2.0, 0.17453292012214661)
			r34 = fma(r32, r35, r29)
			r32 = (0.0 - r16)
			r16 = (r38 + r32)
			r32 = (r40 * r6)
			r29 = fma(r52, r2, r39)
			r39 = fma(r44, r35, r15)
			r15 = fma(r46, r35, r13)
			r13 = (r40 * r9)
			r40 = (r45 * 1)
			r45 = fma(r52, r7, r32)
			r32 = fma(r16, r5, r29)
			r29 = (r3 >= 0.31000000238418579)
			r46 = (r29 and 1.0 or 0.0)
			r29 = fma(r52, r10, r13)
			r52 = (r3 >= 1)
			r3 = (r52 and 1.0 or 0.0)
			r52 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r44 = fma(r16, r8, r45)
			r45 = (0.0 + r32)
			r32 = r45
			r26 = (0.0 - r46)
			r54 = fma(r51, r26, r51)
			r26 = (r47 * 1)
			r47 = fma(r16, r11, r29)
			r29 = (0.0 + r44)
			r44 = (r45 * r45)
			r45 = (0.0 - r3)
			r16 = fma(r46, r45, r46)
			r45 = fma(r41, r54, r34)
			r41 = fma(r42, r54, r39)
			r42 = (0.0 + r47)
			r47 = fma(r43, r54, r15)
			r43 = A.ScaleAttr[2]
			r54 = fma(r29, r29, r44)
			r44 = (r33 * 1)
			r33 = fma(r37, r16, r45)
			r45 = A.ScaleAttr[3]
			r37 = fma(r48, r16, r41)
			r48 = fma(r49, r16, r47)
			r47 = A.ScaleAttr[4]
			r16 = fma(r42, r42, r54)
			r54 = A.LocalPosAttr[1]
			r49 = A.LocalPosAttr[2]
			r41 = A.LocalPosAttr[3]
			r15 = (r53 * r26)
			r39 = sqrt(r16)
			r16 = (r21 * r40)
			r34 = (r25 * r44)
			r46 = (r44 * r35)
			r44 = (r26 * r52)
			r26 = (r40 * r13)
			r40 = fma(r15, (-2.0), r53)
			r15 = fma(r16, (-2.0), r21)
			r16 = fma(r34, (-2.0), r25)
			r34 = fma(r46, (-2.0), r35)
			r46 = fma(r44, (-2.0), r52)
			r52 = fma(r26, (-2.0), r13)
			r13 = (r12 + (-0.5))
			r12 = (r19 + (-0.5))
			r19 = (r39 < 0.0010000000474974513)
			r39 = (r17 + (-0.5))
			r17 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r37)
			r37 = fma(r3, 0, r48)
			r48 = fma(r13, 6.2831854820251465, r46)
			r13 = fma(r12, 6.2831854820251465, r52)
			r12 = fma(r39, 6.2831854820251465, r34)
			r34 = r42
			r42 = r29
			if r19 then
				r19 = (r36 * r9)
				r29 = (r36 * r6)
				r39 = (r36 * r4)
				r52 = fma(r50, r10, r19)
				r19 = fma(r50, r7, r29)
				r29 = fma(r50, r2, r39)
				r39 = fma(r38, r11, r52)
				r52 = fma(r38, r8, r19)
				r19 = fma(r38, r5, r29)
				r29 = (0.0 + r39)
				r39 = (0.0 + r52)
				r52 = (0.0 + r19)
				r32 = r52
				r34 = r29
				r42 = r39
			end
			r39 = (r32 * r32)
			r29 = (r34 * r28)
			r52 = (r42 * r20)
			r19 = fma(r38, r47, r41)
			r38 = A.EmtMat0Attr[4]
			r41 = fma(r36, r47, r54)
			r36 = A.EmtMat1Attr[4]
			r54 = fma(r42, r42, r39)
			r39 = (r29 == r52)
			r29 = fma(r50, r47, r49)
			r50 = fma(r40, r1, r48)
			r48 = fma(r15, r1, r13)
			r13 = (r41 * r4)
			r4 = fma(r34, r34, r54)
			r54 = (r41 * r9)
			r9 = rsq(r4)
			r4 = (r41 * r6)
			r41 = fma(r16, r1, r12)
			r12 = fma(r29, r2, r13)
			r13 = (r33 * r43)
			if r39 then
				r33 = fma(r14, 0.0010000000474974513, r20)
				r22 = r33
			end
			r33 = sin(r48)
			r20 = fma(r29, r10, r54)
			r54 = fma(r29, r7, r4)
			if r39 then
				r29 = fma(r30, 0.0010000000474974513, r18)
				r24 = r29
			end
			r29 = fma(r19, r5, r12)
			if r39 then
				r39 = fma(r31, 0.0010000000474974513, r28)
				r27 = r39
			end
			r39 = (r9 * r42)
			r42 = (r9 * r34)
			r34 = (r9 * r32)
			r32 = A.EmtMat2Attr[4]
			K[17] = (r29 + r38)
			r29 = fma(r19, r8, r54)
			r54 = cos(r50)
			r8 = fma(r19, r11, r20)
			r19 = sin(r50)
			r50 = (0.0 - r22)
			r20 = (r39 * r50)
			r50 = (0.0 - r24)
			r11 = (r42 * r50)
			r50 = (0.0 - r27)
			r38 = (r34 * r50)
			K[20] = (r29 + r36)
			r29 = cos(r41)
			r36 = (0.0 - r27)
			r27 = (0.0 - r20)
			r20 = fma(r42, r36, r27)
			r36 = sin(r41)
			r41 = (0.0 - r22)
			r22 = (0.0 - r11)
			r11 = fma(r34, r41, r22)
			r41 = (0.0 - W[17][1])
			r22 = (K[17] + r41)
			r41 = (0.0 - r24)
			r24 = (0.0 - r38)
			r38 = fma(r39, r41, r24)
			r41 = (r37 * r45)
			r37 = (0.0 - W[17][2])
			r45 = (K[20] + r37)
			r37 = (r20 * r20)
			r24 = (r23 * r17)
			r23 = (r22 * r22)
			r22 = cos(r48)
			K[15] = (r13 * D[3][3])
			r13 = (r19 * r33)
			K[22] = (r41 * D[3][4])
			r41 = fma(r11, r11, r37)
			r37 = (r54 * r33)
			K[8] = (r8 + r32)
			r8 = fma(r45, r45, r23)
			r45 = (r54 * r29)
			K[11] = (r24 * D[3][2])
			r24 = fma(r38, r38, r41)
			r41 = rsq(r24)
			r24 = (r22 * r19)
			r23 = (r22 * r54)
			r54 = (r33 * r29)
			r33 = (r22 * r29)
			r22 = (0.0 - r37)
			r32 = fma(r36, r24, r22)
			r22 = (0.0 - r24)
			r24 = fma(r36, r37, r22)
			r37 = fma(r36, r23, r13)
			r22 = (r45 * r34)
			r48 = (0.0 - W[17][3])
			r17 = (K[8] + r48)
			r48 = fma(r36, r13, r23)
			r13 = (r20 * r41)
			r20 = (r11 * r41)
			r11 = (r38 * r41)
			r38 = (r45 * r39)
			r41 = (r37 * r34)
			r23 = (r45 * r42)
			r45 = (0.0 - r13)
			r27 = fma(r36, r45, r22)
			r22 = fma(r17, r17, r8)
			r8 = (r39 * r11)
			r17 = sqrt(r22)
			r22 = (r37 * r42)
			r45 = (r19 * r29)
			r29 = (r37 * r39)
			r37 = (0.0 - r20)
			r19 = fma(r36, r37, r38)
			r38 = fma(r33, r13, r41)
			r41 = (0.0 - r11)
			r37 = fma(r36, r41, r23)
			r36 = (r42 * r13)
			r41 = (0.0 - r8)
			r8 = fma(r42, r20, r41)
			r41 = fma(r33, r11, r22)
			r22 = fma(r33, r20, r29)
			r29 = (r24 * r34)
			r33 = (r24 * r39)
			r23 = (r34 * r20)
			r50 = (0.0 - r36)
			r36 = fma(r34, r11, r50)
			K[19] = fma(r45, r8, r27)
			K[16] = fma(r32, r8, r38)
			r38 = fma(r54, r13, r29)
			r29 = fma(r54, r20, r33)
			r33 = (0.0 - r23)
			r23 = fma(r39, r13, r33)
			K[14] = fma(r45, r36, r19)
			K[21] = fma(r48, r8, r38)
			K[12] = fma(r45, r23, r37)
			r45 = (r24 * r42)
			K[10] = fma(r32, r36, r22)
			K[13] = fma(r32, r23, r41)
			r41 = mn(r17, 4.5)
			r17 = fma(r54, r11, r45)
			K[9] = fma(r48, r36, r29)
			K[18] = (r41 * 0.22222222222222221)
			K[7] = fma(r48, r23, r17)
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[15] * r5)
			r5 = (K[22] * r7)
			r7 = (K[11] * r8)
			r8 = (r6 * K[19])
			r9 = (r6 * K[14])
			r10 = fma(r7, K[16], r8)
			r8 = (r6 * K[12])
			r6 = fma(r7, K[10], r9)
			r9 = fma(r5, K[21], r10)
			r10 = fma(r7, K[13], r8)
			r7 = fma(r5, K[9], r6)
			r6 = (0.0 + r9)
			r9 = fma(r5, K[7], r10)
			r10 = (0.0 + r7)
			r7 = fma(K[18], r6, K[17])
			r6 = (0.0 + r9)
			r9 = fma(K[18], r10, K[20])
			r10 = (r7 * W[0][1])
			r5 = (r7 * W[1][1])
			r8 = (r7 * W[2][1])
			r11 = fma(K[18], r6, K[8])
			r6 = (r7 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r8)
			r8 = (r7 * W[3][1])
			r13 = fma(r9, W[9][2], r6)
			r6 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r5)
			r5 = fma(r9, W[3][2], r8)
			r8 = fma(r11, W[9][3], r13)
			r13 = (r6 + W[0][4])
			r6 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r11, W[3][3], r5)
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r10 + W[3][4])
			r10 = fma(r6, W[7][2], r5)
			r5 = fma(r6, W[6][2], r14)
			r14 = (r7 * W[11][1])
			r6 = (r7 * W[8][1])
			r7 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r5)
			r13 = fma(r9, W[11][2], r14)
			r14 = fma(r9, W[8][2], r6)
			r6 = (r8 + W[9][4])
			r8 = fma(r12, W[7][4], r7)
			r7 = fma(r12, W[6][4], r10)
			r10 = (1.0 / r8)
			r8 = fma(r11, W[11][3], r13)
			r13 = fma(r11, W[8][3], r14)
			r14 = (r8 + W[11][4])
			r8 = (r13 + W[8][4])
			r13 = (r7 * r10)
			r10 = (r13 * r14)
			r2 = r8
			r3 = r6
			r1 = r10
			r4 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

